import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../session/presentation/session_controller.dart';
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
      if (userId != null) unawaited(registerIfAllowed());
    }, fireImmediately: true);
    unawaited(_openInitial());
  }

  final Ref _ref;
  final _subs = <StreamSubscription<Object?>>[];

  /// Registers the token when permission was already granted. Never asks.
  Future<void> registerIfAllowed() async {
    final push = _ref.read(pushServiceProvider);
    if (await push.permission() != PushPermission.granted) return;
    final token = await push.token();
    if (token != null) await _register(token);
  }

  /// Shows the system prompt, then registers on a yes.
  Future<PushPermission> requestAndRegister() async {
    final result = await _ref.read(pushServiceProvider).requestPermission();
    if (result == PushPermission.granted) await registerIfAllowed();
    return result;
  }

  Future<void> _register(String token) async {
    if (_ref.read(authUserIdProvider).value == null) return;
    final locale = PlatformDispatcher.instance.locale.languageCode == 'en'
        ? 'en'
        : 'tr';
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
  }

  Future<void> _openInitial() async {
    final tap = await _ref.read(pushServiceProvider).initialTap();
    if (tap != null) open(tap);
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
    const tabs = {Routes.today, Routes.play, Routes.us};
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
