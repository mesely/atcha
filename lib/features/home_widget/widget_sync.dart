import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../app/app_locale.dart';
import '../../app/env.dart';
import '../../app/router.dart';
import '../../app/theme_choice.dart';
import '../../core/storage/preferences.dart';
import '../../design/art/art.dart';
import '../../design/tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/locale_registry.dart';
import '../inbox/presentation/inbox_providers.dart';
import '../session/presentation/avatar_providers.dart';
import '../session/presentation/session_controller.dart';
import '../today/domain/daily_round.dart';
import '../today/domain/today_payload.dart';
import '../today/presentation/today_controller.dart';
import '../us/presentation/us_providers.dart';
import '../us/weekly/weekly_data.dart';
import 'widget_faces.dart';
import 'widget_renderer.dart';
import 'widget_snapshot.dart';

const widgetShowNamesKey = 'widget.show_names';
final widgetShowNamesProvider = NotifierProvider<WidgetNamePreference, bool>(
  WidgetNamePreference.new,
);

class WidgetNamePreference extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(widgetShowNamesKey) ?? true;
  void set(bool show) {
    state = show;
    unawaited(
      ref.read(sharedPreferencesProvider).setBool(widgetShowNamesKey, show),
    );
  }
}

const widgetFocusKey = 'widget.focus';

/// The medium widget's lead: this week (`week`) or days together (`days`).
final widgetFocusProvider = NotifierProvider<WidgetFocusPreference, String>(
  WidgetFocusPreference.new,
);

class WidgetFocusPreference extends Notifier<String> {
  @override
  String build() =>
      ref.read(sharedPreferencesProvider).getString(widgetFocusKey) == 'days'
      ? 'days'
      : 'week';
  void set(String focus) {
    state = focus == 'days' ? 'days' : 'week';
    unawaited(
      ref.read(sharedPreferencesProvider).setString(widgetFocusKey, state),
    );
  }
}

abstract interface class WidgetStore {
  /// [labels] (from [widgetLabels]) are written when given; a background
  /// push update leaves the last ones in place.
  Future<void> write(
    AtchaWidgetSnapshot snapshot, {
    Map<String, String>? labels,
  });
}

class NativeWidgetStore implements WidgetStore {
  @override
  Future<void> write(
    AtchaWidgetSnapshot snapshot, {
    Map<String, String>? labels,
  }) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Same closed snapshot for WidgetKit, through the shared App Group.
      if (!Env.iosWidgetEnabled) return;
      await HomeWidget.setAppGroupId('group.app.atcha.atcha');
      await HomeWidget.saveWidgetData(
        'snapshot',
        jsonEncode(snapshot.toJson()),
      );
      if (labels != null) {
        await HomeWidget.saveWidgetData('labels', jsonEncode(labels));
      }
      await HomeWidget.updateWidget(iOSName: 'AtchaWidget');
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final c = AtchaColors.forVariant(
      snapshot.theme == 'sun'
          ? AtchaThemeVariant.yellow
          : AtchaThemeVariant.red,
    );
    await HomeWidget.saveWidgetData('snapshot', jsonEncode(snapshot.toJson()));
    if (labels != null) {
      await HomeWidget.saveWidgetData('labels', jsonEncode(labels));
    }
    await HomeWidget.saveWidgetData(
      'background',
      c.backgroundPrimary.toARGB32(),
    );
    await HomeWidget.saveWidgetData('ink', c.textPrimary.toARGB32());
    await HomeWidget.saveWidgetData('secondary', c.textSecondary.toARGB32());
    await HomeWidget.saveWidgetData('accent', c.rose.toARGB32());
    for (final name in [
      'AtchaSmallWidgetProvider',
      'AtchaMediumWidgetProvider',
    ]) {
      await HomeWidget.updateWidget(androidName: name);
    }
  }
}

final widgetStoreProvider = Provider<WidgetStore>((ref) => NativeWidgetStore());

/// Runs once per app scope. Metadata only; a signed-out/unlinked user clears
/// the shared native snapshot. Updates are serialized to prevent stale writes.
final widgetSyncProvider = Provider<void>((ref) {
  var serial = Future<void>.value();
  Timer? renderTimer;
  ref.onDispose(() => renderTimer?.cancel());
  void update() {
    final s = ref.read(sessionProvider).value;
    final p = ref.read(todayControllerProvider).value?.payload;
    final events = ref.read(inboxProvider).value;
    final latest = events == null || events.isEmpty ? null : events.first;
    final theme = ref.read(themeChoiceProvider) == AtchaThemeVariant.yellow
        ? 'sun'
        : 'red';
    final showNames = ref.read(widgetShowNamesProvider);
    final week = ref.read(weeklyOverviewProvider).value?.current;

    final snapshot = s?.isConnected != true
        ? AtchaWidgetSnapshot(theme: theme, showNames: showNames)
        : AtchaWidgetSnapshot(
            coupleId: s!.couple!.id,
            partnerName: s.partner?.firstName ?? '',
            showNames: showNames,
            theme: theme,
            states: AtchaWidgetSnapshot.todayStates(p),
            kind: latest?.kind ?? '',
            targetType: latest?.targetType,
            targetId: latest?.available == true ? latest?.targetId : null,
            eventAt: latest?.createdAt,
            focus: ref.read(widgetFocusProvider),
            // The same count Biz shows (its story-origin rules included).
            days: ref.read(usCoupleClockProvider).dayNumber ?? 0,
            week: week == null
                ? const {}
                : {
                    'start': week.data['week_start'],
                    'end_at': week.data['week_end_at'],
                    'answers': week.answers,
                    'games': week.games,
                    'same': week.same,
                    'different': week.different,
                  },
          );
    final labels = widgetLabels(
      l10nForTag(ref.read(contentLanguageProvider)),
      days: snapshot.days,
    );
    final store = ref.read(widgetStoreProvider);
    serial = serial
        .then((_) => store.write(snapshot, labels: labels))
        .catchError((Object _) {});
    // The pictures follow a moment later, once a burst of changes settles.
    renderTimer?.cancel();
    renderTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!ref.mounted) return;
      final faces = ref.read(widgetFacesProvider);
      serial = serial.then((_) => faces.render(ref)).catchError((Object _) {});
    });
  }

  ref
    ..listen(sessionProvider, (_, _) => update())
    ..listen(todayControllerProvider, (_, _) => update())
    ..listen(inboxProvider, (_, _) => update())
    ..listen(themeChoiceProvider, (_, _) => update())
    ..listen(weeklyOverviewProvider, (_, _) => update())
    ..listen(usCoupleClockProvider, (_, _) => update())
    ..listen(widgetShowNamesProvider, (_, _) => update())
    ..listen(widgetFocusProvider, (_, _) => update())
    ..listen(contentLanguageProvider, (_, _) => update())
    // Kept alive here so the widget gets your photos once their links load.
    ..listen(myAvatarImageProvider, (_, _) => update())
    ..listen(partnerAvatarImageProvider, (_, _) => update());
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    // A widget added while the app was in the background gets its pictures
    // the next time the app comes forward.
    final lifecycle = AppLifecycleListener(onResume: update);
    ref.onDispose(lifecycle.dispose);
    Uri? pending;
    void open(Uri? uri) {
      if (!ref.mounted) return;
      if (ref.read(sessionProvider).value == null) {
        pending = uri;
        return;
      }
      final route = widgetRoute(uri);
      if (route != null) ref.read(routerProvider).push(route);
    }

    final sub = HomeWidget.widgetClicked.listen(open);
    ref.onDispose(() => unawaited(sub.cancel()));
    unawaited(HomeWidget.initiallyLaunchedFromHomeWidget().then(open));
    ref.listen(sessionProvider, (_, next) {
      if (next.value != null && pending != null) {
        final uri = pending;
        pending = null;
        open(uri);
      }
    });
  }
});

/// Draws the home-screen widgets' faces (Android): "Bu hafta biz" as the
/// card Biz shows, and one card per thing of Today you have not answered
/// yet, which the widget turns through every 20 minutes. Only when a widget
/// is on the home screen; nothing private beyond what the app shows on
/// Today (the question's words, never an answer).
abstract interface class WidgetFaces {
  Future<void> render(Ref ref);
}

final widgetFacesProvider = Provider<WidgetFaces>(
  (ref) => const NativeWidgetFaces(),
);

class NativeWidgetFaces implements WidgetFaces {
  const NativeWidgetFaces();

  /// Today's faces the widget can turn through (question, quiz, game).
  static const int maxToday = 3;

  @override
  Future<void> render(Ref ref) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if ((await HomeWidget.getInstalledWidgets()).isEmpty) return;
    final session = ref.read(sessionProvider).value;
    final locale = ref.read(effectiveLocaleProvider);
    final l10n = lookupAppLocalizations(
      atchaLocaleFor(locale)?.locale ?? fallbackLocale,
    );
    final variant = ref.read(themeChoiceProvider);
    final showNames = ref.read(widgetShowNamesProvider);
    Future<void> draw(String key, Widget face, Size size) async {
      final png = await renderWidgetFace(
        face,
        size: size,
        variant: variant,
        locale: locale,
      );
      if (png == null) return;
      await HomeWidget.saveFile(key, png, extension: 'png');
    }

    final connected = session?.isConnected == true;
    final week = ref.read(weeklyOverviewProvider).value?.current;
    if (connected && week != null && session != null) {
      await draw(
        'week_face',
        WeekWidgetFace(
          week: week,
          days: ref.read(usCoupleClockProvider).dayNumber ?? 0,
          yourName: showNames ? session.me.firstName : '',
          partnerName: showNames ? session.partner?.firstName ?? '' : '',
          yourImage: showNames ? ref.read(myAvatarImageProvider) : null,
          partnerImage: showNames ? ref.read(partnerAvatarImageProvider) : null,
        ),
        weekWidgetSize,
      );
    } else {
      await HomeWidget.saveWidgetData<String>('week_face', null);
    }

    final payload = ref.read(todayControllerProvider).value?.payload;
    final faces = connected && payload != null
        ? todayWidgetFaces(
            payload,
            l10n,
            language: contentLanguage(locale),
            partnerName: showNames
                ? session!.partner?.firstName ??
                      l10n.todaySummaryPartnerFallback
                : l10n.todaySummaryPartnerFallback,
          )
        : const <TodayWidgetFace>[];
    for (final (i, face) in faces.indexed) {
      await draw('today_$i', face, todayWidgetSize);
      await HomeWidget.saveWidgetData<String>(
        'today_desc_$i',
        [face.label, face.title, ?face.subtitle, face.status].join('. '),
      );
    }
    await HomeWidget.saveWidgetData<int>('today_count', faces.length);
    for (final name in [
      'AtchaSmallWidgetProvider',
      'AtchaMediumWidgetProvider',
    ]) {
      await HomeWidget.updateWidget(androidName: name);
    }
  }
}

/// What the Today widget turns through: each of the question, the quiz and
/// the game that you have not answered yet (locked ones left out), with the
/// art Today gives them; or one closing card when nothing is left.
List<TodayWidgetFace> todayWidgetFaces(
  TodayPayload payload,
  AppLocalizations l10n, {
  required String language,
  required String partnerName,
}) {
  final rounds = payload.rounds;
  final art = AtchaArtwork.forToday([
    (packId: payload.item?.packId, fallback: AtchaArtwork.dailyQuestion),
    for (final r in [rounds?.quiz, rounds?.game])
      (packId: r?.packId, fallback: AtchaArtwork.forGameType(r?.gameTypeId)),
  ]);
  final open = <TodayWidgetFace Function(int index, int count)>[];
  final item = payload.item;
  if (item != null && !item.status.myAnswered && !payload.locked('question')) {
    open.add(
      (i, n) => TodayWidgetFace(
        slot: 'question',
        label: l10n.todayQuestionLabel,
        title: item.prompt.resolve(language),
        status: item.status.partnerAnswered
            ? l10n.widgetStatePartner
            : l10n.todayAnswer,
        art: art[0] ?? AtchaArtwork.dailyQuestion,
        index: i,
        count: n,
      ),
    );
  }
  for (final (slot, r, label, artIndex) in [
    ('quiz', rounds?.quiz, l10n.todayQuizLabel, 1),
    ('game', rounds?.game, l10n.todayGameLabel, 2),
  ]) {
    if (r == null || r.total == 0 || r.myAnswered >= r.total) continue;
    if (payload.locked(slot)) continue;
    final DailyRound round = r;
    final topic = round.packTitle?.resolve(language);
    open.add(
      (i, n) => TodayWidgetFace(
        slot: slot,
        label: label,
        title: round.title.resolve(language),
        subtitle: topic == null
            ? null
            : slot == 'quiz'
            ? l10n.todayQuizInvitation(topic)
            : l10n.todayGameInvitation(topic),
        status: round.myAnswered == 0 ? l10n.playStart : l10n.commonContinue,
        art:
            art[artIndex] ??
            AtchaArtwork.forGameType(round.gameTypeId) ??
            AtchaArtwork.dailyQuestion,
        index: i,
        count: n,
      ),
    );
  }
  if (open.isEmpty) {
    return [
      TodayWidgetFace(
        slot: 'done',
        label: l10n.navToday,
        title: l10n.todaySummaryAllDone,
        status: l10n.todayExploreCta,
        art: art[0] ?? AtchaArtwork.dailyQuestion,
      ),
    ];
  }
  final shown = open.take(NativeWidgetFaces.maxToday).toList();
  return [for (final (i, f) in shown.indexed) f(i, shown.length)];
}

/// Background FCM refresh uses only allowlisted event metadata and preserves
/// the explicit name privacy choice. Foreign/stale events cannot replace it.
Future<void> updateWidgetFromPush(Map<String, Object?> data) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  final raw = await HomeWidget.getWidgetData<String>('snapshot');
  if (raw == null) return;
  final before = AtchaWidgetSnapshot.fromJson((jsonDecode(raw) as Map).cast());
  if (before.coupleId == null || data['couple_id'] != before.coupleId) return;
  final at = DateTime.tryParse('${data['event_at']}');
  if (at == null || (before.eventAt != null && !at.isAfter(before.eventAt!))) {
    return;
  }
  await NativeWidgetStore().write(
    AtchaWidgetSnapshot(
      coupleId: before.coupleId,
      partnerName: before.partnerName,
      showNames: before.showNames,
      theme: before.theme,
      states: before.states,
      kind: data['kind'] as String? ?? '',
      targetType: data['target_type'] as String?,
      targetId: data['target_id'] as String?,
      eventAt: at,
      focus: before.focus,
      days: before.days,
      week: parsePushWeek(data['week_stats']) ?? before.week,
    ),
  );
}

/// A malformed optional metadata field must not break notification delivery.
Map<String, Object?>? parsePushWeek(Object? raw) {
  if (raw is! String) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final safe = safeWidgetWeek(decoded.cast<String, Object?>());
    return safe.isEmpty ? null : safe;
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}
