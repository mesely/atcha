import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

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
import '../memories/domain/memory.dart';
import '../memories/presentation/memory_providers.dart';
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
      await _reloadIos();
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
  final startedAt = DateTime.now();
  var memoriesWatched = false;
  late final void Function() update;
  void watchMemories() {
    if (memoriesWatched) return;
    memoriesWatched = true;
    ref.listen(memoriesProvider, (_, _) => update());
  }

  ref.onDispose(() => renderTimer?.cancel());
  update = () {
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
    // Never while the app is starting; after that, at most one drawing every
    // few seconds. A drawing already waiting is kept (not pushed back), so
    // a provider that changes often cannot starve the widgets; it reads the
    // latest state when it runs.
    if (renderTimer?.isActive ?? false) return;
    final sinceStart = DateTime.now().difference(startedAt);
    final wait = sinceStart < _startupQuiet
        ? _startupQuiet - sinceStart
        : const Duration(seconds: 3);
    renderTimer = Timer(wait, () {
      if (!ref.mounted) return;
      final faces = ref.read(widgetFacesProvider);
      serial = serial
          .then((_) => faces.render(ref, watchMemories: watchMemories))
          .catchError((Object _) {});
    });
  };

  ref
    ..listen(sessionProvider, (_, _) => update())
    ..listen(todayControllerProvider, (_, _) => update())
    ..listen(inboxProvider, (_, _) => update())
    ..listen(themeChoiceProvider, (_, _) => update())
    ..listen(usCoupleClockProvider, (_, _) => update())
    ..listen(widgetShowNamesProvider, (_, _) => update())
    ..listen(widgetFocusProvider, (_, _) => update())
    ..listen(contentLanguageProvider, (_, _) => update())
    // Kept alive here so the widget gets your photos once their links load.
    ..listen(myAvatarImageProvider, (_, _) => update())
    ..listen(partnerAvatarImageProvider, (_, _) => update());
  // The week's numbers only matter to the widget snapshot (Biz asks for them
  // itself), so reading them waits until the app has started: Today's own
  // request goes first, and the week costs one request less at start.
  final weekTimer = Timer(_startupQuiet, () {
    if (!ref.mounted) return;
    ref.listen(weeklyOverviewProvider, (_, _) => update());
    update();
  });
  ref.onDispose(weekTimer.cancel);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    // A widget added while the app was in the background gets its pictures
    // the next time the app comes forward.
    final lifecycle = AppLifecycleListener(onResume: () => update());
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

/// How long after the app starts before widget pictures may be drawn.
const _startupQuiet = Duration(seconds: 8);

/// Draws the home-screen widgets' faces: "Bu hafta biz" as the card Biz
/// shows (in five sizes), one card per thing of Today you have not answered
/// yet (turned every 20 minutes), and your memories' photos (turned every 5
/// minutes). Only for widgets that are on the home screen, and only when
/// what they show changed since the last drawing (a signature per kind is
/// kept), so opening the app normally draws nothing. Nothing private beyond
/// what the app shows (the question's words, never an answer).
abstract interface class WidgetFaces {
  /// [watchMemories] is called once a photo widget is on the home screen,
  /// so memories are loaded and followed only then.
  Future<void> render(Ref ref, {void Function()? watchMemories});
}

final widgetFacesProvider = Provider<WidgetFaces>(
  (ref) => const NativeWidgetFaces(),
);

class NativeWidgetFaces implements WidgetFaces {
  const NativeWidgetFaces();

  /// Today's faces the widget can turn through (question, quiz, game).
  static const int maxToday = 3;

  /// Memories the photo widget turns through.
  static const int maxMemories = 6;

  @override
  Future<void> render(Ref ref, {void Function()? watchMemories}) async {
    if (kIsWeb) return;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    if (ios && !Env.iosWidgetEnabled) return;
    if (!ios && defaultTargetPlatform != TargetPlatform.android) return;
    if (ios) await HomeWidget.setAppGroupId('group.app.atcha.atcha');
    final installed = await HomeWidget.getInstalledWidgets();
    bool has(String android, String iosKind) => installed.any(
      (w) =>
          (w.androidClassName?.endsWith(android) ?? false) ||
          w.iOSKind == iosKind,
    );
    final wantWeek = has('AtchaMediumWidgetProvider', 'AtchaWeekWidget');
    final wantToday = has('AtchaSmallWidgetProvider', 'AtchaTodayWidget');
    final wantMemories = has('AtchaMemoryWidgetProvider', 'AtchaMemoryWidget');
    if (!wantWeek && !wantToday && !wantMemories) return;

    final prefs = ref.read(sharedPreferencesProvider);
    final session = ref.read(sessionProvider).value;
    final locale = ref.read(effectiveLocaleProvider);
    final l10n = lookupAppLocalizations(
      atchaLocaleFor(locale)?.locale ?? fallbackLocale,
    );
    final variant = ref.read(themeChoiceProvider);
    final showNames = ref.read(widgetShowNamesProvider);
    final connected = session?.isConnected == true && session != null;
    final base = '${variant.name}|$locale|$showNames';

    /// Draws [faces] when their signature changed; returns whether it drew.
    Future<bool> drawAll(
      String kind,
      String signature,
      List<(String key, Widget face, Size size)> faces,
    ) async {
      final sig = _fnv('$base|$signature');
      final prefKey = 'widget.faces.$kind';
      final first = faces.isEmpty ? null : faces.first.$1;
      final stored = first == null
          ? null
          : await HomeWidget.getWidgetData<String>(first);
      final present = stored != null && File(stored).existsSync();
      if (prefs.getString(prefKey) == sig && (faces.isEmpty || present)) {
        return false;
      }
      try {
        for (final (key, face, size) in faces) {
          // A breath between faces keeps the app's own frames smooth.
          await Future<void>.delayed(const Duration(milliseconds: 60));
          final png = await renderWidgetFace(
            face,
            size: size,
            variant: variant,
            locale: locale,
          );
          if (png == null) return false;
          await HomeWidget.saveFile(key, png, extension: 'png');
        }
      } on Object catch (e, s) {
        // One kind failing leaves the others (and the text layout) in place.
        debugPrint('widget faces ($kind): $e\n$s');
        return false;
      }
      await prefs.setString(prefKey, sig);
      return true;
    }

    var drew = false;
    final week = ref.read(weeklyOverviewProvider).value?.current;
    if (wantWeek && connected && week != null) {
      final yourImage = showNames ? ref.read(myAvatarImageProvider) : null;
      final partnerImage = showNames
          ? ref.read(partnerAvatarImageProvider)
          : null;
      final data = WeekFaceData(
        week: week,
        days: ref.read(usCoupleClockProvider).dayNumber ?? 0,
        yourName: showNames ? session.me.firstName : '',
        partnerName: showNames ? session.partner?.firstName ?? '' : '',
        yourImage: yourImage,
        partnerImage: partnerImage,
      );
      drew |= await drawAll(
        'week',
        [
          week.data,
          data.days,
          data.yourName,
          data.partnerName,
          session.avatarPath,
          session.partner?.avatarPath,
          yourImage != null,
          partnerImage != null,
        ].join('|'),
        [
          ('week_face', WeekWidgetFace(data), weekWidgetSize),
          ('week_square', WeekSquareFace(data), weekSquareSize),
          ('week_strip', WeekStripFace(data), weekStripSize),
          ('week_mini', WeekMiniFace(data), weekMiniSize),
          ('week_tall', WeekTallFace(data), weekTallSize),
        ],
      );
    }

    final payload = ref.read(todayControllerProvider).value?.payload;
    if (wantToday && connected && payload != null) {
      final faces = todayWidgetFaces(
        payload,
        l10n,
        language: contentLanguage(locale),
        partnerName: showNames
            ? session.partner?.firstName ?? l10n.todaySummaryPartnerFallback
            : l10n.todaySummaryPartnerFallback,
      );
      final changed = await drawAll(
        'today',
        [
          for (final f in faces)
            [f.slot, f.title, f.subtitle, f.status, f.art.name].join('~'),
        ].join('|'),
        [for (final (i, f) in faces.indexed) ('today_$i', f, todayWidgetSize)],
      );
      if (changed) {
        for (final (i, f) in faces.indexed) {
          await HomeWidget.saveWidgetData<String>(
            'today_desc_$i',
            [f.label, f.title, ?f.subtitle, f.status].join('. '),
          );
        }
        await HomeWidget.saveWidgetData<int>('today_count', faces.length);
      }
      drew |= changed;
    }

    if (wantMemories) watchMemories?.call();
    final memories = wantMemories && connected
        ? await ref
              .read(memoriesProvider.future)
              .timeout(const Duration(seconds: 10))
              .catchError((Object _) => const <Memory>[])
        : null;
    if (wantMemories && connected && memories != null) {
      final shown = [
        for (final m in memories)
          if (m.photos.isNotEmpty) m,
      ].take(maxMemories).toList();
      const dpr = 2.5;
      final faces = <(String, Widget, Size)>[];
      for (final (i, m) in shown.indexed) {
        final photo = ref.read(storedPhotoProvider(m.photos.first.storagePath));
        final day = DateFormat.yMMMMd(locale.toLanguageTag())
            .format(m.happenedOn);
        faces
          ..add((
            'memory_sq_$i',
            MemoryWidgetFace(
              photo: photo.sized(memorySquareSize.width, dpr),
              title: m.title,
              day: day,
            ),
            memorySquareSize,
          ))
          ..add((
            'memory_wide_$i',
            MemoryWidgetFace(
              photo: photo.sized(memoryWideSize.width, dpr),
              title: m.title,
              day: day,
              place: m.locationLabel,
              wide: true,
            ),
            memoryWideSize,
          ));
      }
      final changed = await drawAll(
        'memories',
        [
          for (final m in shown)
            [
              m.id,
              m.title,
              m.locationLabel,
              m.happenedOn.toIso8601String(),
              m.photos.first.storagePath,
            ].join('~'),
        ].join('|'),
        faces,
      );
      if (changed) {
        for (final (i, m) in shown.indexed) {
          await HomeWidget.saveWidgetData<String>(
            'memory_desc_$i',
            [m.title, ?m.locationLabel].join('. '),
          );
          await HomeWidget.saveWidgetData<String>('memory_id_$i', m.id);
        }
        await HomeWidget.saveWidgetData<int>('memory_count', shown.length);
      }
      drew |= changed;
    }

    if (!drew) return;
    if (ios) {
      await _reloadIos();
      return;
    }
    for (final name in [
      'AtchaSmallWidgetProvider',
      'AtchaMediumWidgetProvider',
      'AtchaMemoryWidgetProvider',
    ]) {
      await HomeWidget.updateWidget(androidName: name);
    }
  }
}

/// The WidgetKit kinds in ios/AtchaWidget (one bundle, three widgets).
Future<void> _reloadIos() async {
  for (final kind in [
    'AtchaTodayWidget',
    'AtchaWeekWidget',
    'AtchaMemoryWidget',
  ]) {
    await HomeWidget.updateWidget(iOSName: kind);
  }
}

/// FNV-1a, stable across runs (a signature kept between launches).
String _fnv(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16);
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
        art: AtchaArtwork.connectedMoment,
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
