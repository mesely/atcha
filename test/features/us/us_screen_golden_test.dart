@Tags(['golden'])
library;

import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/us/data/us_cache.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_us_repository.dart';
import '../../fakes/play_showcase.dart';
import '../../helpers/pump.dart';
import 'us_test_harness.dart';

/// Screen renders of Biz for the visual critic. Output:
/// `test/features/us/goldens/us_<state>_<device>.png`.
void main() {
  Future<void> golden(String name, AtchaDevice device) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/us_${name}_${device.name}.png'),
  ).whenComplete(() => debugDisableShadows = true);

  FakeUsRepository rich() => FakeUsRepository(
    rows: UsFixtures.richHistory(),
    insights: UsFixtures.insights(),
  );

  // Four topics begun, at different depths (one with a long name), so the
  // Rozetlerimiz shelf is in the rich renders.
  FakePackCatalogRepository topics() =>
      FakePackCatalogRepository(catalog: PlayShowcase.packCatalog())
        ..together = const {
          'romantik': 22,
          'kayin_aile': 9,
          'derin': 6,
          'gelecek': 2,
        };

  for (final device in [
    AtchaDevice.small,
    AtchaDevice.standard,
    AtchaDevice.large,
  ]) {
    testWidgets('rich light ${device.name}', (tester) async {
      await pumpUs(
        tester,
        overrides: usOverrides(
          session: UsFixtures.richSession(),
          repository: rich(),
          prefs: await testPrefs(),
          packs: topics(),
        ),
        device: device,
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('rich_light', device);
    });
  }

  testWidgets('rich dark standard', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: rich(),
        prefs: await testPrefs(),
        packs: topics(),
      ),
      brightness: Brightness.dark,
      forGolden: true,
    );
    await golden('rich_dark', AtchaDevice.standard);
  });

  testWidgets('rich timeline, tall canvas', (tester) async {
    const device = AtchaDevice(
      name: 'standard_tall',
      size: Size(393, 3600),
      padding: EdgeInsets.only(top: 59, bottom: 34),
    );
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: rich(),
        prefs: await testPrefs(),
        packs: topics(),
      ),
      device: device,
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('rich_light', device);
  });

  testWidgets('rich text 2.0', (tester) async {
    final device = AtchaDevice.standard.withHeight(
      1800,
      name: 'standard_text2x',
    );
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: rich(),
        prefs: await testPrefs(),
        packs: topics(),
      ),
      device: device,
      textScale: 2,
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('rich_light', device);
  });

  testWidgets('early couple, whole timeline', (tester) async {
    const device = AtchaDevice(
      name: 'standard_tall',
      size: Size(393, 3800),
      padding: EdgeInsets.only(top: 59, bottom: 34),
    );
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.earlySession(),
        repository: FakeUsRepository(
          rows: UsFixtures.earlyHistory(),
          insights: UsFixtures.insights(
            answered: 6,
            memories: 0,
            games: 0,
            topPack: null,
            sameTotal: 0,
            same: 0,
            surprises: 0,
            totalAnswered: 20,
          ),
        ),
        prefs: await testPrefs(),
      ),
      device: device,
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('early_light', device);
  });

  testWidgets('new couple', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.newSession(),
        repository: FakeUsRepository(insights: UsFixtures.emptyInsights()),
        prefs: await testPrefs(),
        // Their first day: nothing shared this week yet.
        weekly: FakeWeeklyRepository(
          week: const {
            'answered_together': 0,
            'same': 0,
            'different': 0,
            'games': 0,
          },
        ),
      ),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('new_light', AtchaDevice.standard);
  });

  testWidgets('solo', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.soloSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('solo_light', AtchaDevice.standard);
  });

  testWidgets('solo text 2.0', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.soloSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
      textScale: 2,
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden(
      'solo_light',
      AtchaDevice.standard.withHeight(852, name: 'standard_text2x'),
    );
  });

  testWidgets('loading', (tester) async {
    final repo = rich()..gate = Completer<void>();
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: repo,
        prefs: await testPrefs(),
      ),
      forGolden: true,
    );
    await golden('loading_light', AtchaDevice.standard);
    repo.gate!.complete();
  });

  testWidgets('error', (tester) async {
    final repo = rich()..failure = const OfflineFailure();
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: repo,
        prefs: await testPrefs(),
      ),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('error_light', AtchaDevice.standard);
  });

  testWidgets('offline with cached first page', (tester) async {
    final prefs = await testPrefs();
    final cached = parseTimelinePage(UsFixtures.richHistory().reversed.toList())
      ..sort((a, b) => b.at.compareTo(a.at));
    await UsCache(prefs).saveFirstPage('u-selman', cached.take(30).toList());
    final repo = rich()..failure = const OfflineFailure();
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: repo,
        prefs: prefs,
        online: false,
      ),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('offline_light', AtchaDevice.standard);
  });
}
