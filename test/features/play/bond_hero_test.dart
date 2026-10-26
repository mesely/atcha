import 'package:atcha/features/play/data/pack_catalog_repository.dart';
import 'package:atcha/features/play/presentation/hub/bond_blocks.dart';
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
}
