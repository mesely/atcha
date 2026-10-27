// ignore_for_file: prefer_const_literals_to_create_immutables
import 'package:atcha/design/design.dart';
import 'package:atcha/features/play/data/pack_catalog_repository.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/domain/topic_bond.dart';
import 'package:atcha/features/play/presentation/hub/bond_blocks.dart';
import 'package:atcha/features/play/presentation/hub/hub_cards.dart';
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
    expect(find.text('Yakınlık aşaması'), findsOneWidget);
    expect(find.text('Güven aşamasına 3 soru kaldı'), findsOneWidget);
    expect(find.textContaining('Hangisini Seçerdin?'), findsOneWidget);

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

  testWidgets('a topic card shows its stars and its stage', (tester) async {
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
    await pumpScreen(
      tester,
      Scaffold(
        body: Center(
          child: ThemeCard(
            pack: pack,
            bond: const TopicBond(together: 17, total: 146),
            onPressed: () {},
          ),
        ),
      ),
    );
    // Trust: three stars lit, two outlined.
    expect(find.byIcon(AtchaIcons.starFill), findsNWidgets(3));
    expect(find.byIcon(AtchaIcons.star), findsNWidgets(2));
    expect(find.text('Güven'), findsOneWidget);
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
    expect(find.text('Bu konuyu neden önerdik?'), findsOneWidget);
    // Begun (5 together, 6 to the next stage): close to the next stage.
    expect(find.text('Bir sonraki aşamaya yakınsınız'), findsOneWidget);
    expect(find.text('Öneri gün içinde değişir'), findsOneWidget);
    // Not a grade, said in the first lines.
    expect(find.textContaining('Bir not ya da puan değil'), findsOneWidget);

    // "Başka bir konu" closes the sheet and asks for another suggestion.
    await tester.tap(find.byKey(const ValueKey('bond-why-another')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bond-why-sheet')), findsNothing);
  });

  testWidgets('"Başka bir konu" on the card is an invitation, not an icon', (
    tester,
  ) async {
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
    expect(find.text('Başka bir konu'), findsOneWidget);
    expect(find.text('Neden bu?'), findsOneWidget);
    expect(find.text('Hemen oyna'), findsOneWidget);
  });
}
