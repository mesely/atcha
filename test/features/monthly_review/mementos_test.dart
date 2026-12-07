import 'package:atcha/app/router.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/guides/presentation/guide_providers.dart';
import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/presentation/card_view.dart';
import 'package:atcha/features/monthly_review/presentation/mementos_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/fake_us_repository.dart';
import '../../helpers/pump.dart';
import 'fake_review_repository.dart';
import 'review_harness.dart';

MonthlyCard card(
  int month, {
  SealLevel seal = SealLevel.full,
  List<CardWord> words = const [],
  String scene = 'lying',
  String topic = 'lod_01',
  List<ReviewAnswer> mine = const [],
  List<ReviewAnswer> theirs = const [],
}) => MonthlyCard(
  id: 'c$month',
  month: DateTime.utc(2026, month),
  scene: scene,
  seal: seal,
  words: words,
  topic: topic,
  myAnswers: mine,
  theirAnswers: theirs,
);

/// October's card as the server sends it now: the word, and the topic they
/// chose, each with both answers.
MonthlyCard october() => card(
  10,
  words: const [
    CardWord(mine: true, text: 'Yoğun'),
    CardWord(mine: false, text: 'Tatlı'),
  ],
  mine: const [
    ReviewAnswer(key: 'opn_01', body: 'Yoğun'),
    ReviewAnswer(key: 'lod_01', heart: 4),
  ],
  theirs: const [
    ReviewAnswer(key: 'opn_01', body: 'Tatlı'),
    ReviewAnswer(key: 'lod_01', heart: 2),
  ],
);

GuideSessionSummary journey({
  required String id,
  required String title,
  required DateTime completedAt,
}) => GuideSessionSummary(
  id: id,
  guideId: 'g-$id',
  title: LocalizedText({'tr': title}),
  total: 5,
  myAnswered: 5,
  partnerAnswered: 5,
  createdAt: completedAt.subtract(const Duration(days: 3)),
  completedAt: completedAt,
);

Finder key(String k) => find.byKey(ValueKey(k));

Future<GoRouter> pumpMementos(
  WidgetTester tester, {
  FakeMonthlyReviewRepository? repo,
  List<GuideSessionSummary> journeys = const [],
  SessionSnapshot? session,
  AtchaDevice? device,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool forGolden = false,
  AtchaThemeVariant variant = AtchaThemeVariant.red,
}) async {
  final router = GoRouter(
    initialLocation: Routes.mementos,
    routes: [
      GoRoute(path: Routes.mementos, builder: (_, _) => const MementosScreen()),
      GoRoute(
        path: '/us/cards/:month',
        builder: (_, s) =>
            MonthlyCardScreen(monthKey: s.pathParameters['month']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  final List<Override> overrides = [
    ...await reviewOverrides(
      repo: repo ?? FakeMonthlyReviewRepository(),
      now: DateTime.utc(2026, 10, 24, 9),
      session: session ?? UsFixtures.richSession(),
    ),
    guideSessionsProvider.overrideWith((ref) async => journeys),
    // The fixture couple with the pictures they chose: Selman wears Selo,
    // Hilal Hilo.
    ...castFaces(),
  ];
  await pumpScreen(
    tester,
    ProviderScope(
      overrides: overrides,
      child: Router.withConfig(config: router),
    ),
    device: device ?? AtchaDevice.standard.withHeight(2400, name: 'tall'),
    textScale: textScale,
    brightness: brightness,
    forGolden: forGolden,
    variant: variant,
  );
  await precacheCastFaces(tester);
  await settle(tester);
  return router;
}

void main() {
  testWidgets('a chronology: month and year headings, postcards, journeys '
      'and days of your story, newest first', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..cardList = [october(), card(9, seal: SealLevel.half, scene: 'picnic')];
    await pumpMementos(
      tester,
      repo: repo,
      journeys: [
        journey(
          id: 'a',
          title: 'Birbirinizi dinlemek',
          completedAt: DateTime.utc(2026, 10, 12, 18),
        ),
      ],
    );
    expect(find.text('HATIRALARIMIZ'), findsOneWidget);
    expect(key('memento-card-2026-10'), findsOneWidget);
    expect(key('memento-card-2026-09'), findsOneWidget);
    expect(find.text('Birbirinizi dinlemek'), findsOneWidget);
    expect(find.text('Yolculuğu tamamladınız'.toUpperCase()), findsOneWidget);
    // Headings group them: October holds the card and the journey.
    expect(find.text('EKİM 2026'), findsOneWidget);
    expect(find.text('EYLÜL 2026'), findsOneWidget);
    // Not an inventory: nothing counted, no levels, no progress to fill.
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('/'), findsNothing);
    expect(find.textContaining('XP'), findsNothing);
    expect(find.textContaining('rozet'), findsNothing);
    // A half sealed one says where it stands, gently.
    expect(find.text('Sen “Konuştuk” dedin, sıra Hilal’de'), findsOneWidget);
    // The postcard keeps its question and what each of you answered.
    expect(find.byKey(const ValueKey('qa-lod_01')), findsOneWidget);
    expect(find.text('KONUŞMAK İÇİN SEÇTİĞİNİZ'), findsOneWidget);
    expect(find.text(reviewItems['lod_01']!.prompt), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r': Sık sık$')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r': Nadiren$')), findsOneWidget);
    // A card without answers (an older one) has no note.
    expect(find.byKey(const ValueKey('qa-opn_01')), findsNothing);
    // Milestones of the story sit beneath, as stamps.
    expect(find.textContaining('Hikâyeniz başladı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each answer wears its own person\'s face: Selman (you) '
      'Selo, Hilal Hilo', (tester) async {
    final repo = FakeMonthlyReviewRepository()..cardList = [october()];
    await pumpMementos(tester, repo: repo);
    final note = find.byKey(const ValueKey('qa-lod_01'));
    expect(
      faceAssetBeside(tester, 'Selman', within: note),
      'assets/atcha/cast/avatar_selo.webp',
    );
    expect(
      faceAssetBeside(tester, 'Hilal', within: note),
      'assets/atcha/cast/avatar_hilo.webp',
    );
  });

  testWidgets('a postcard opens its own page', (tester) async {
    final repo = FakeMonthlyReviewRepository()..cardList = [card(10)];
    // The month's review state is what the card page reads.
    repo
      ..partnerStart(testPlan)
      ..meStarted = true
      ..meSubmitted = true
      ..partnerSubmitted = true
      ..revealed = true
      ..meDone = true
      ..partnerDone = true;
    for (final k in testPlan) {
      repo.mine[k] = words(k, 'x');
    }
    await pumpMementos(tester, repo: repo);
    await tester.tap(key('memento-card-2026-10'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.text('Ekim sizinle geçti', findRichText: true), findsOneWidget);
  });

  testWidgets('a couple with no date and nothing kept yet: an empty state '
      'with a reason, not zeros', (tester) async {
    await pumpMementos(
      tester,
      session: UsFixtures.session(status: CoupleStatus.active),
    );
    expect(
      find.text('Hatıralarınız burada birikecek', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('0'), findsNothing);
  });

  testWidgets('journeys that are not finished are not keepsakes', (
    tester,
  ) async {
    await pumpMementos(
      tester,
      session: UsFixtures.session(status: CoupleStatus.active),
      journeys: [
        GuideSessionSummary(
          id: 'open',
          guideId: 'g',
          title: const LocalizedText({'tr': 'Yarım kalan'}),
          total: 5,
          myAnswered: 2,
          partnerAnswered: 1,
          createdAt: DateTime.utc(2026, 10),
        ),
      ],
    );
    expect(find.text('Yarım kalan'), findsNothing);
  });

  for (final (name, scale, brightness) in [
    ('2x text', 2.0, Brightness.light),
    ('dark', 1.0, Brightness.dark),
  ]) {
    testWidgets('renders without overflow: $name', (tester) async {
      final repo = FakeMonthlyReviewRepository()..cardList = [october()];
      await pumpMementos(
        tester,
        repo: repo,
        textScale: scale,
        brightness: brightness,
        journeys: [
          journey(
            id: 'a',
            title: 'Birbirinizi dinlemek',
            completedAt: DateTime.utc(2026, 10, 12, 18),
          ),
        ],
      );
      expect(tester.takeException(), isNull);
    });
  }
}
