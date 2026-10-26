import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_locale.dart';
import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../l10n/locale_registry.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../today/domain/daily_round.dart';
import '../../today/domain/today_payload.dart';
import '../../today/presentation/today_controller.dart';
import '../data/ios_local_notifications.dart';
import '../data/push_service.dart';
import '../domain/push_route.dart';

/// Keeps this device registered for the signed-in user (once they allowed
/// notifications) and opens tapped notifications.
class PushCoordinator {
  PushCoordinator(this._ref) {
    final push = _ref.read(pushServiceProvider);
    _subs
      ..add(push.taps.listen(open))
      ..add(push.tokenRefresh.listen((t) => unawaited(_register(t))));
    _ref.listen(authUserIdProvider.select((v) => v.value), (_, userId) {
      if (userId != null) {
        unawaited(registerIfAllowed().catchError((Object _) {}));
      } else if (push is IosLocalNotifications) {
        unawaited(
          push
              .sync(null, language: _ref.read(contentLanguageProvider))
              .catchError((Object _) {}),
        );
      }
    }, fireImmediately: true);
    // A new app language re-registers the device, so pushes and iPhone
    // reminders speak it from then on.
    _ref.listen(contentLanguageProvider, (_, _) {
      if (_ref.read(authUserIdProvider).value != null) {
        unawaited(registerIfAllowed().catchError((Object _) {}));
      }
    });
    if (push is IosLocalNotifications) {
      _ref.listen(notificationPrefsProvider, (_, next) {
        if (next.hasValue && _ref.read(authUserIdProvider).value != null) {
          unawaited(
            push
                .sync(
                  next.value,
                  language: _ref.read(contentLanguageProvider),
                  habitHour: _habitHour,
                )
                .catchError((Object _) {}),
          );
        }
      }, fireImmediately: true);
      // 1.0.9, iPhone without remote push: what Today knows plans the
      // device's own reminders (your hour, tonight's topic) and the badge.
      _ref.listen(todayControllerProvider, (_, next) {
        final payload = next.value?.payload;
        if (payload == null || _ref.read(authUserIdProvider).value == null) {
          return;
        }
        unawaited(_syncLocal(push, payload));
      });
    }
    unawaited(_openInitial());
  }

  final Ref _ref;
  final _subs = <StreamSubscription<Object?>>[];

  /// The hour this user usually answers, from the last Today read.
  int? _habitHour;

  Future<void> _syncLocal(IosLocalNotifications push, TodayPayload p) async {
    final language = _ref.read(contentLanguageProvider);
    final prefs = _ref.read(notificationPrefsProvider).value;
    if (p.habitHour != _habitHour) {
      _habitHour = p.habitHour;
      await push
          .sync(prefs, language: language, habitHour: _habitHour)
          .catchError((Object _) {});
    }
    final hour = (prefs?.reminderAuto ?? true)
        ? (p.habitHour ?? 20)
        : (prefs?.reminderHour ?? 20);
    await push.planTonight(
      // "Bu akşam konuşalım" is gone from the product: nothing is planned
      // (and a reminder planned by an older version is cancelled).
      enabled: false,
      hour: hour,
      body: l10nForTag(language).localTonightBody,
    );
    await push.setBadge(waitingOnYou(p));
  }

  /// Registers the token when permission was already granted. Never asks.
  Future<void> registerIfAllowed() async {
    final push = _ref.read(pushServiceProvider);
    if (await push.permission() != PushPermission.granted) return;
    final userId = _ref.read(authUserIdProvider).value;
    if (push is IosLocalNotifications && userId != null) {
      final prefs = await _ref.read(notificationPrefsProvider.future);
      if (_ref.read(authUserIdProvider).value != userId) return;
      await push.sync(prefs, language: _ref.read(contentLanguageProvider));
    }
    final token = await push.token();
    if (token != null) await _register(token);
  }

  /// Shows the system prompt, then registers on a yes.
  Future<PushPermission> requestAndRegister() async {
    final result = await _ref.read(pushServiceProvider).requestPermission();
    if (result == PushPermission.granted) {
      await registerIfAllowed();
    }
    return result;
  }

  Future<void> _register(String token) async {
    if (_ref.read(authUserIdProvider).value == null) return;
    final locale = _ref.read(contentLanguageProvider);
    try {
      await _ref.read(rpcInvokerProvider)('register_device', {
        'p_token': token,
        'p_platform': _ref.read(pushServiceProvider).platform,
        'p_locale': locale,
      });
    } on Object {
      // Retried on the next launch or token refresh.
    }
  }

  Future<void> unregister() async {
    final push = _ref.read(pushServiceProvider);
    final token = await push.token();
    if (token != null) {
      try {
        await _ref.read(rpcInvokerProvider)('unregister_device', {
          'p_token': token,
        });
      } on Object {
        /* FCM rotation below also invalidates offline stale tokens. */
      }
    }
    if (push is FirebasePushService) await push.resetToken();
    if (push is IosLocalNotifications) {
      await push.sync(null, language: _ref.read(contentLanguageProvider));
    }
  }

  /// A notification that launched the app. Until the session is known the
  /// router redirects every location (splash, then the entry screens), which
  /// would drop the tapped route; so this waits for the signed-in user's
  /// session and opens nothing for a signed-out or not yet onboarded user.
  Future<void> _openInitial() async {
    final tap = await _ref.read(pushServiceProvider).initialTap();
    if (tap == null) return;
    final String? userId;
    try {
      userId = await _ref.read(authUserIdProvider.future);
    } on Object {
      return;
    }
    if (userId == null) return;
    final session = await _sessionOf(userId);
    if (session == null || !session.onboarded) return;
    await _leftEntryScreens(_ref.read(routerProvider));
    open(tap);
  }

  /// The loaded session of [userId]; null on an error or after 20 s. The
  /// first states on launch can be a passing "signed out" or a loading one.
  Future<SessionSnapshot?> _sessionOf(String userId) {
    final done = Completer<SessionSnapshot?>();
    final sub = _ref.listen(sessionProvider, (_, next) {
      if (done.isCompleted || next.isLoading) return;
      if (next.hasError) {
        done.complete(null);
      } else if (next.value?.userId == userId) {
        done.complete(next.value);
      }
    }, fireImmediately: true);
    return done.future
        .timeout(const Duration(seconds: 20), onTimeout: () => null)
        .whenComplete(sub.close);
  }

  /// Completes once the router has moved past splash and the entry screens
  /// (it lands on Today for an onboarded user), so a pushed route stays on
  /// top instead of being replaced by that redirect. The delegate moves
  /// first; the route information it reports back after the frame would
  /// otherwise replace a pushed route, so both must agree. Checked once per
  /// frame, for at most about ten seconds.
  Future<void> _leftEntryScreens(GoRouter router) async {
    const entry = {
      '',
      Routes.splash,
      Routes.welcome,
      Routes.auth,
      Routes.authCode,
      Routes.onboarding,
    };
    bool settled() =>
        !entry.contains(router.routerDelegate.currentConfiguration.uri.path) &&
        !entry.contains(router.routeInformationProvider.value.uri.path);
    for (var frame = 0; frame < 600 && !settled(); frame++) {
      await SchedulerBinding.instance.endOfFrame;
    }
  }

  void open(PushTap tap) {
    unawaited(
      _ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.notificationOpened,
            props: {AnalyticsProp.source: tap.kind},
          ),
    );
    if (tap.nid case final nid?) unawaited(_markOpened(nid));
    final route = pushRoute(tap);
    final router = _ref.read(routerProvider);
    // Tab roots replace the stack; anything deeper is pushed on top.
    const tabs = {
      Routes.today,
      Routes.play,
      Routes.discuss,
      Routes.memories,
      Routes.us,
    };
    if (tabs.contains(route)) {
      router.go(route);
    } else {
      unawaited(router.push<Object?>(route));
    }
  }

  /// Closes the delivery funnel on the server (queued → sent → opened).
  Future<void> _markOpened(int nid) async {
    try {
      await _ref.read(rpcInvokerProvider)('mark_notification_opened', {
        'p_id': nid,
      });
    } on Object {
      // Telemetry only; the tap itself already worked.
    }
  }

  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
  }
}

final pushCoordinatorProvider = Provider<PushCoordinator>((ref) {
  final c = PushCoordinator(ref);
  ref.onDispose(c.dispose);
  return c;
});

/// What waits for you on Today (1.0.9 badge): a question or round your
/// partner already answered, and unread messages on today's threads.
int waitingOnYou(TodayPayload p) {
  var n = 0;
  final item = p.item;
  if (item != null && item.status.partnerAnswered && !item.status.myAnswered) {
    n++;
  }
  for (final r in [?p.rounds?.quiz, ?p.rounds?.game]) {
    if (r.state == DailyRoundState.yourTurn &&
        r.partnerAnswered > r.myAnswered) {
      n++;
    }
    n += r.unreadCount;
  }
  return n + (p.discussion?.unreadCount ?? 0);
}
