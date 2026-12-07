// ignore_for_file: prefer_const_literals_to_create_immutables
import 'package:atcha/design/design.dart';
import 'package:atcha/features/play/data/pack_catalog_repository.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/domain/topic_bond.dart';
import 'package:atcha/features/play/presentation/hub/bond_blocks.dart';
import 'package:atcha/features/play/presentation/hub/topic_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

void main() {
  testWidgets('the next step: a topic, its stage, one tap to play it', (
    tester,
  ) async {
    final kit = PlayKit();
    final packs = FakePackCatalogRepository()..together = {'eglenceli': 5};
    await pumpScreen(
      tester,
      const Scaffold(body: BondHero(locked: false)),
      overrides: [
        ...await kit.overrides(),
        packCatalogRepositoryProvider.overrideWithValue(packs),
      ],
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Eğlenceli'), findsOneWidget);
    // The stage it is in, by name and as a stage; no count of what is left
    // to the next.
    expect(find.text('Aşinalık aşaması'), findsOneWidget);
    expect(find.textContaining('soru kaldı'), findsNothing);
    // The game it will play is in the button's words for a screen reader,
    // without a count of questions.
    expect(find.bySemanticsLabel(RegExp('Hangisini Seçerdin')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('soru')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('bond-play')));
    await tester.pump(const Duration(milliseconds: 100));
    // One tap starts that game in that topic (the screen then opens it).
    expect(kit.play.started, hasLength(1));
    expect(kit.play.started.single.game, 'would_you_rather');
    expect(kit.play.started.single.pack, 'eglenceli');
    await tester.pumpAndSettle();
  });

  testWidgets('the locked free plan leads to Plus, not to a refusal', (
    tester,
  ) async {
    final kit = PlayKit();
    await pumpScreen(
      tester,
      const Scaffold(body: BondHero(locked: true)),
      overrides: [
        ...await kit.overrides(),
        packCatalogRepositoryProvider.overrideWithValue(
          FakePackCatalogRepository(),
        ),
      ],
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const ValueKey('bond-play')), findsOneWidget);
    expect(kit.play.started, isEmpty);
  });

  testWidgets('a topic tile shows its stars and its stage', (tester) async {
    final pack = ThemePack.fromJson({
      'id': 'romantik',
      'title': {'tr': 'Romantik'},
      'description': {'tr': ''},
      'tone': 'light',
      'is_premium': false,
      'locked': false,
      'question_count': 146,
      'guide_count': 0,
      'games': <Object?>[],
    });
    const bond = TopicBond(together: 17, total: 146);
    await pumpScreen(
      tester,
      Scaffold(
        body: Center(
          child: TopicTile(pack: pack, bond: bond, onPressed: () {}),
        ),
      ),
    );
    // Understanding is the third stage: three stars lit, two outlined.
    expect(litStars(bond), 3);
    expect(find.byType(StarRow), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'Romantik[\s\S]*Anlayış')),
      findsOneWidget,
    );
    // A topic you have not begun together has no star lit.
    expect(litStars(const TopicBond(together: 0, total: 146)), 0);
  });

  testWidgets('"Neden bu?" opens a sheet that names the signals, and an '
      'invitation to another topic', (tester) async {
    final kit = PlayKit();
    final packs = FakePackCatalogRepository()..together = {'eglenceli': 5};
    await pumpScreen(
      tester,
      const Scaffold(
        body: SingleChildScrollView(child: BondHero(locked: false)),
      ),
      overrides: [
        ...await kit.overrides(),
        packCatalogRepositoryProvider.overrideWithValue(packs),
      ],
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byKey(const ValueKey('bond-why')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bond-why-sheet')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('bond-why-sheet')),
        matching: find.text('Neden bu?', findRichText: true),
      ),
      findsOneWidget,
    );
    // Begun (5 together, 6 to the next stage): close to the next stage,
    // named, not counted.
    expect(find.text('Bir sonraki aşamaya yakınsınız'), findsOneWidget);
    expect(find.text('Sırada Anlayış aşaması var.'), findsOneWidget);
    expect(find.textContaining('soru kaldı'), findsNothing);
    // No time was asked about: no minutes, only that the suggestion moves.
    expect(find.text('Seçtiğiniz süreye uygun'), findsNothing);
    expect(find.text('Öneri gün içinde değişir'), findsOneWidget);
    // No lead sentence over the reasons: they speak for themselves.
    expect(find.textContaining('yaptıklarınıza'), findsNothing);
    expect(find.textContaining('Bir not ya da puan değil'), findsNothing);

    // "Daha az göster" closes the sheet and asks for another suggestion.
    await tester.tap(find.byKey(const ValueKey('bond-why-another')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bond-why-sheet')), findsNothing);
  });

  testWidgets('one primary button the width of the card, one quiet link, '
      'both easy to hit', (tester) async {
    final kit = PlayKit();
    await pumpScreen(
      tester,
      const Scaffold(
        body: SingleChildScrollView(child: BondHero(locked: false)),
      ),
      overrides: [
        ...await kit.overrides(),
        packCatalogRepositoryProvider.overrideWithValue(
          FakePackCatalogRepository(),
        ),
      ],
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Oyna'), findsOneWidget);
    expect(find.text('Neden bu?'), findsOneWidget);
    // "Daha az göster" is in the "Neden bu?" sheet only, not on the card.
    expect(find.text('Daha az göster'), findsNothing);
    expect(find.byKey(const ValueKey('bond-another')), findsNothing);
    final paper = tester.getSize(find.byType(AtPaper));
    final play = tester.getSize(find.byKey(const ValueKey('bond-play')));
    final why = tester.getSize(find.byKey(const ValueKey('bond-why')));
    expect(play.height, greaterThanOrEqualTo(48));
    expect(play.width, greaterThan(paper.width * .8));
    expect(why.height, greaterThanOrEqualTo(48));
  });
}
