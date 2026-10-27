// 1.0.7 lock pass: Today's art, language wording and the other final
// refinements, each pinned by a focused check.
import 'dart:convert';
import 'dart:io';

import 'package:atcha/core/text/tr_case.dart';
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/duel/duel_screen.dart';
import 'package:atcha/features/memories/data/history_repository.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/question/presentation/widgets/hearts_rank.dart';
import 'package:atcha/features/today/domain/daily_round.dart';
import 'package:atcha/features/today/presentation/widgets/daily_question_invitation.dart';
import 'package:atcha/features/today/presentation/widgets/today_loop.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
import 'package:atcha/features/today/presentation/widgets/today_rows.dart';
import 'package:atcha/features/together/presentation/couple_faces.dart';
import 'package:atcha/features/us/weekly/monthly_checkin.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:atcha/l10n/locale_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Every content pack in the 1.0.7 catalog (tool/v107/content/src).
const _packs = [
  'aile',
  'anilar',
  'birlikte_yasam',
  'bizim_evde',
  'derin',
  'dugun_nisan',
  'eglenceli',
  'evlilik',
  'flortoz',
  'gelecek',
  'gelenek_degerler',
  'gunluk',
  'iletisim',
  'iyi_haber',
  'kariyer',
  'kayin_aile',
  'kiskanclik',
  'onarim_baglanma',
  'para',
  'para_hayat',
  'romantik',
  'sinirlar',
  'sosyal_hayat',
  'takdir_minnet',
  'uzak_mesafe',
];

void main() {
  group("Today's art", () {
    test('every topic has three different looks, all built in both themes', () {
      for (final pack in _packs) {
        final looks = AtchaArtwork.topicVariants(pack);
        expect(looks, isNotNull, reason: pack);
        expect(looks!.toSet(), hasLength(3), reason: pack);
        for (final a in looks) {
          for (final v in AtchaThemeVariant.values) {
            expect(a.isBuilt(v), isTrue, reason: '$pack: ${a.key} $v');
          }
        }
      }
    });

    test('question, quiz and game from one topic show three images', () {
      for (final pack in _packs) {
        final art = AtchaArtwork.forToday([
          (packId: pack, fallback: AtchaArtwork.dailyQuestion),
          (packId: pack, fallback: AtchaArtwork.gameWhoMore),
          (packId: pack, fallback: AtchaArtwork.gameThisOrThat),
        ]);
        expect(art.nonNulls.toSet(), hasLength(3), reason: pack);
      }
    });

    test('never a repeat, whatever the mix of topics', () {
      for (final a in _packs) {
        for (final b in _packs) {
          for (final c in ['romantik', 'para', 'uzak_mesafe', 'nope']) {
            final art = AtchaArtwork.forToday([
              (packId: a, fallback: AtchaArtwork.dailyQuestion),
              (packId: b, fallback: AtchaArtwork.gameWhoMore),
              (packId: c, fallback: AtchaArtwork.gameThisOrThat),
            ]);
            expect(art.nonNulls.toSet(), hasLength(3), reason: '$a/$b/$c');
          }
        }
      }
    });

    test('deterministic: the same day always gives the same art', () {
      List<AtchaArtwork?> pick() => AtchaArtwork.forToday([
        (packId: 'gunluk', fallback: AtchaArtwork.dailyQuestion),
        (packId: 'gunluk', fallback: AtchaArtwork.gameWhoMore),
        (packId: 'romantik', fallback: AtchaArtwork.gameThisOrThat),
      ]);
      expect(pick(), pick());
    });

    test('the daily question shows its topic, not the generic bubble', () {
      for (final pack in _packs) {
        final art = AtchaArtwork.forToday([
          (packId: pack, fallback: AtchaArtwork.dailyQuestion),
        ]).single;
        expect(art, isNot(AtchaArtwork.dailyQuestion), reason: pack);
        // The question's own screen uses the same first look.
        expect(art, AtchaArtwork.forTopic(pack));
      }
    });
  });

  group('Today pre-completion line', () {
    test('a warm invitation before anything is done, in every language', () {
      const open = [TodayStep.open, TodayStep.open, TodayStep.open];
      for (final l in atchaLocales) {
        final text = todaySummary(open, language: l.code);
        expect(text, isNotNull, reason: l.code);
        expect(text, lookupAppLocalizations(l.locale).todayInviteStart);
      }
      // Without a quiz or a game there are not three things to promise.
      expect(todaySummary(open, complete: false), isNull);
      // Once something is done the line says what is left instead.
      expect(
        todaySummary([TodayStep.both, TodayStep.open, TodayStep.open]),
        isNot(
          lookupAppLocalizations(atchaLocales.first.locale).todayInviteStart,
        ),
      );
    });
  });

  group('language wording', () {
    test('Telefon Varsayılanı, and the platform word in every language', () {
      final expected = {
        'tr': 'Telefon Varsayılanı',
        'en': 'System default',
        'es': 'Predeterminado del sistema',
        'pt-BR': 'Padrão do sistema',
        'de': 'Systemstandard',
        'fr': 'Langue du système',
        'uk': 'Системна за замовчуванням',
      };
      for (final l in atchaLocales) {
        expect(
          lookupAppLocalizations(l.locale).settingsLanguageSystem,
          expected[l.code],
          reason: l.code,
        );
      }
    });

    test('no supported language is described as partial or coming soon', () {
      final weak = RegExp(
        r'core content|questions on the way|coming soon|temel içerik|'
        r'yeni sorular ekleniyor|contenido básico|conteúdo essencial|'
        r'grundinhalte|contenu de base|базовий вміст',
        caseSensitive: false,
      );
      for (final f in Directory('lib/l10n').listSync().whereType<File>()) {
        if (!f.path.endsWith('.arb')) continue;
        final arb = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
        for (final e in arb.entries) {
          if (e.value is! String) continue;
          expect(
            weak.hasMatch(e.value! as String),
            isFalse,
            reason: '${f.path}: ${e.key}',
          );
        }
      }
    });
  });

  group('Kaç Kalp? result', () {
    testWidgets('hearts, no "3 kalp" on screen, the number for screen '
        'readers; an old 0 renders', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(
        tester,
        const Scaffold(
          body: Column(
            children: [HeartsAnswer(value: 3), HeartsAnswer(value: 0)],
          ),
        ),
      );
      expect(find.textContaining('kalp'), findsNothing);
      expect(find.bySemanticsLabel('3 kalp'), findsOneWidget);
      expect(find.bySemanticsLabel('Kalp yok'), findsOneWidget);
      expect(find.byType(AtIcon), findsNWidgets(10));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('fits two narrow cards side by side', (tester) async {
      await pumpScreen(
        tester,
        const Scaffold(
          body: Row(
            children: [
              SizedBox(width: 96, child: HeartsAnswer(value: 5, size: 30)),
              SizedBox(width: 96, child: HeartsAnswer(value: 1, size: 30)),
            ],
          ),
        ),
        device: AtchaDevice.small,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Geçmiş: saved conversations only', () {
    HistoryDay day(String activity, String date) => HistoryDay.fromJson({
      'day': date,
      'answered': 1,
      'learned': {
        'prompt': const {'tr': 'Soru'},
        'text': 'Cevap',
        'activity_id': activity,
      },
    });

    test('a conversation shows only when one of you saved it', () {
      final days = [
        day('a-saved', '2026-10-12'),
        day('a-revealed', '2026-10-11'),
        day('a-reacted', '2026-10-10'),
        HistoryDay.fromJson(const {'day': '2026-10-09', 'answered': 2}),
      ];
      final shown = savedConversationDays(days, {'a-saved'});
      expect(shown.map((d) => d.learned!.activityId), ['a-saved']);
      expect(savedConversationDays(days, const {}), isEmpty);
    });
  });

  group('multilingual Today cards', () {
    final round = DailyRound.fromJson(const {
      'slot': 'quiz',
      'activity_id': 'a-1',
      'game_type_id': 'who_more',
      'title': {
        'tr': 'Kim Daha Çok?',
        'de': 'Wer von uns beiden eher?',
        'uk': 'Хто з нас частіше?',
        'pt-BR': 'Quem de nós dois mais?',
        'en': 'Who is more likely?',
      },
      'pack': {
        'id': 'kayin_aile',
        'title': {
          'tr': 'Kayın aile',
          'de': 'Schwiegerfamilie und Familienbesuche',
          'uk': 'Родина партнера та сімейні візити',
          'pt-BR': 'Família do parceiro e visitas de família',
          'en': 'In-laws and family visits',
        },
      },
      'total': 5,
    });
    const prompt = {
      'tr': 'Birlikte geçirdiğimiz en sıradan ama en güzel gün hangisiydi?',
      'de':
          'Welcher ganz gewöhnliche Tag mit dir war eigentlich der schönste, '
          'den wir zusammen hatten?',
      'uk': 'Який звичайнісінький день разом був насправді найкращим?',
      'pt-BR':
          'Qual foi o dia mais comum e, ao mesmo tempo, mais bonito juntos?',
    };
    for (final locale in const [
      Locale('tr'),
      Locale('de'),
      Locale('uk'),
      Locale('pt', 'BR'),
    ]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('${locale.toLanguageTag()} ${scale}x: cards grow with '
            'their words, nothing clips', (tester) async {
          await pumpScreen(
            tester,
            ProviderScope(
              overrides: await PlayKit().overrides(),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      DailyQuestionInvitation(
                        prompt:
                            prompt[locale.toLanguageTag() == 'pt-BR'
                                ? 'pt-BR'
                                : locale.languageCode]!,
                        status: 'Cevapla',
                        art: AtchaArtwork.topicHome,
                        onPressed: () {},
                      ),
                      const SizedBox(height: 12),
                      TodayRow(
                        entry: TodayEntry(
                          slot: TodaySlot.quiz,
                          label: 'Bugünün Quiz’i',
                          title: localizedRoundTitle(round, locale),
                          subtitle: 'Romantik',
                          status: 'Hilal bekleniyor',
                          cta: 'Oyna',
                          you: FaceState.done,
                          partner: FaceState.open,
                          gameTypeId: round.gameTypeId,
                          onOpen: () {},
                        ),
                        rail: RailState.mine,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            device: AtchaDevice.small,
            textScale: scale,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('Bu ay nasılız?', () {
    final month = DateTime(2026, 10);
    Future<void> pump(WidgetTester tester, CheckinOverview overview) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            checkinProvider.overrideWith((ref) async => overview),
          ],
          child: const Scaffold(
            body: SingleChildScrollView(child: MonthlyCheckinCard()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('not filled: a real button opens the five themes', (
      tester,
    ) async {
      await pump(
        tester,
        CheckinOverview(month: month, partnerDone: false, history: const []),
      );
      expect(find.text('Bu ay nasılız?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('checkin-fill')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('checkin-save')), findsOneWidget);
      expect(find.byKey(const ValueKey('checkin-yakinlik')), findsOneWidget);
    });

    testWidgets('skipped this month: still one tap to fill it in', (
      tester,
    ) async {
      await pump(
        tester,
        CheckinOverview(month: month, partnerDone: false, history: const []),
      );
      await tester.tap(find.text('Bu ay değil'));
      await tester.pumpAndSettle();
      expect(find.text('Yine de doldur'), findsOneWidget);
    });

    testWidgets('partner done, you not yet: says so and invites', (
      tester,
    ) async {
      await pump(
        tester,
        CheckinOverview(month: month, partnerDone: true, history: const []),
      );
      expect(find.textContaining('doldurdu'), findsOneWidget);
      expect(find.byKey(const ValueKey('checkin-fill')), findsOneWidget);
    });

    testWidgets('yours saved, waiting: you can still change it', (
      tester,
    ) async {
      await pump(
        tester,
        CheckinOverview(
          month: month,
          partnerDone: false,
          history: const [],
          mine: const {
            'yakinlik': 4,
            'destek': 3,
            'iletisim': 5,
            'zaman': 2,
            'eglence': 4,
          },
        ),
      );
      expect(find.byKey(const ValueKey('checkin-change')), findsOneWidget);
      expect(find.textContaining('yan yana'), findsOneWidget);
    });
  });

  group('Keşfet journeys', () {
    for (final variant in AtchaThemeVariant.values) {
      testWidgets('a tall cell is shown whole on the shelf, a wide one '
          'still covers ${variant.name}', (tester) async {
        await pumpScreen(
          tester,
          const Scaffold(
            body: Column(
              children: [
                SizedBox(
                  width: 300,
                  height: 136,
                  child: UniquePrimaryArt('guide:g_guvenebilirsin'),
                ),
                SizedBox(
                  width: 300,
                  height: 136,
                  child: UniquePrimaryArt('guide:g_aileler_ve_biz'),
                ),
              ],
            ),
          ),
          variant: variant,
        );
        // Fitted (whole height, soft sides) only for the tall cell.
        expect(find.byType(ShaderMask), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ShaderMask),
            matching: find.byType(Image),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('script and case', () {
    testWidgets('capitals follow the reader: DEINE in German, İ in Turkish', (
      tester,
    ) async {
      String? de, tr;
      await pumpScreen(
        tester,
        Builder(
          builder: (c) {
            de = localUpper(c, 'deine antwort');
            return const SizedBox();
          },
        ),
        locale: const Locale('de'),
      );
      await pumpScreen(
        tester,
        Builder(
          builder: (c) {
            tr = localUpper(c, 'günün sorusu');
            return const SizedBox();
          },
        ),
      );
      expect(de, 'DEINE ANTWORT');
      expect(tr, 'GÜNÜN SORUSU');
      expect(trUpper('iç'), 'İÇ');
    });

    test('Ukrainian text has Inter, not the phone font', () {
      expect(AtchaType.sansFallback, ['InterCyrillic']);
      expect(AtchaType.displayFallback, ['InterCyrillicDisplay']);
    });
  });

  group('Haftanın Düellosu result', () {
    Future<void> pumpResult(
      WidgetTester tester, {
      Locale locale = const Locale('tr'),
      double textScale = 1,
      AtchaDevice device = AtchaDevice.standard,
    }) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            duelRepositoryProvider.overrideWithValue(_FinishedDuel()),
            duelSignalProvider.overrideWithValue(const NoDuelSignal()),
          ],
          child: const DuelScreen(),
        ),
        locale: locale,
        textScale: textScale,
        device: device,
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('the shared champion with both photos, how long it held, '
        'then the four closest', (tester) async {
      final duel = _FinishedDuel();
      await pumpResult(tester);
      final card = find.byKey(const ValueKey('duel-results'));
      expect(card, findsOneWidget);
      final champion = duel.state.champion;
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('duel-champion'))).data,
        'Tatlı ${champion + 1}',
      );
      expect(find.text(trUpper('Ortak şampiyonunuz')), findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.byType(AtFace)),
        findsNWidgets(2),
      );
      expect(
        find.textContaining('İkiniz de bunu seçtiniz · 61 tur'),
        findsOneWidget,
      );
      for (final (i, o) in duel.state.top(5).skip(1).indexed) {
        expect(find.text('${i + 2}'), findsOneWidget);
        expect(find.text('Tatlı ${o + 1}'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    for (final locale in const [Locale('de'), Locale('uk')]) {
      testWidgets('${locale.toLanguageTag()} 2x on a small phone: the result '
          'wraps instead of running off', (tester) async {
        await pumpResult(
          tester,
          locale: locale,
          textScale: 2,
          device: AtchaDevice.small,
        );
        expect(find.byKey(const ValueKey('duel-results')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('game screen in long languages', () {
    for (final locale in const [
      Locale('de'),
      Locale('uk'),
      Locale('pt', 'BR'),
    ]) {
      testWidgets('${locale.toLanguageTag()} 2x on a small phone: nothing runs '
          'off the screen', (tester) async {
        final kit = PlayKit(
          play: FakePlayRepository(
            sessions: {'a': PlayFixtures.round(myAnswered: 1)},
          ),
        );
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: await kit.overrides(),
            child: const SessionScreen(activityId: 'a'),
          ),
          device: AtchaDevice.small,
          textScale: 2,
          locale: locale,
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });
}

/// A finished week: the challenger took the lead three times, then the third
/// one held for the remaining 61 rounds.
class _FinishedDuel implements DuelRepository {
  _FinishedDuel() {
    var p = DuelProgress.start(64, 'tatli');
    for (var i = 0; i < 63; i++) {
      p = p.pick(leaderWins: i >= 3);
    }
    state = p;
  }

  late final DuelProgress state;

  Map<String, Object?> _json() => {
    'week': '2026-10-12',
    'topic': {
      'id': 'tatli',
      'title': {'tr': 'En iyi tatlı?'},
      'tone': 'light',
      'options': [for (var i = 0; i < 64; i++) 'Tatlı ${i + 1}'],
    },
    'state': state.toJson(),
    'joined_me': true,
    'joined_partner': true,
    'partner_picked': false,
    'conflict': false,
    'finished': true,
  };

  @override
  Future<DuelMatch> match() async => DuelMatch.fromJson(_json());
  @override
  Future<DuelMatch> join() async => DuelMatch.fromJson(_json());
  @override
  Future<DuelMatch> pick(int next, String side) async =>
      DuelMatch.fromJson(_json());
  @override
  Future<DateTime> invite() async => DateTime(2026);
}

String localizedRoundTitle(DailyRound round, Locale locale) =>
    round.title.resolve(locale.languageCode);
