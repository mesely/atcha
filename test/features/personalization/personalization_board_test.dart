import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/personalization/personalization_screen.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/presentation/hub/theme_providers.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_session_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

PackCatalog _catalog() => PackCatalog.fromJson({
  'packs': [
    for (final entry in [
      ('gunluk', 'Günlük'),
      ('derin', 'Derin'),
      ('eglenceli', 'Eğlenceli'),
      ('romantik', 'Romantik'),
      ('iletisim', 'İletişim'),
    ])
      {
        'id': entry.$1,
        'title': {'tr': entry.$2},
        'question_count': 12,
        'games': [
          {'id': 'predict', 'question_count': 12},
        ],
      },
  ],
});

Future<void> _pump(
  WidgetTester tester,
  AtchaThemeVariant variant, {
  double textScale = 1,
  AtchaDevice device = AtchaDevice.standard,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await pumpScreen(
    tester,
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionRepositoryProvider.overrideWithValue(
          FakeSessionRepository(TestSessions.connected()),
        ),
        relationshipPreferencesProvider.overrideWith(
          (ref) async => {
            'stage': 'established',
            'interests': ['derin', 'romantik'],
          },
        ),
        packCatalogProvider.overrideWith((ref) async => _catalog()),
      ],
      child: const PersonalizationScreen(),
    ),
    variant: variant,
    device: device,
    textScale: textScale,
    forGolden: true,
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await settleImages(tester, finishArtFade: true);
}

void main() {
  installTolerantGoldenComparator();

  for (final (variant, look) in [
    (AtchaThemeVariant.red, 'red'),
    (AtchaThemeVariant.yellow, 'yellow'),
  ]) {
    testWidgets('personalization, $look', (tester) async {
      await _pump(
        tester,
        variant,
        device: AtchaDevice.standard.withHeight(1500),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Uzun süredir birlikteyiz'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/personalization_$look.png'),
      ).whenComplete(() => debugDisableShadows = true);
    }, tags: 'golden');
  }

  testGolden('choosing a stage and a topic, then saving', (tester) async {
    await _pump(tester, AtchaThemeVariant.red);
    await tester.tap(find.text('Yeni başladık'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // The two-homes row sits under the stages now; the topics are lower.
    expect(find.text('Ayrı evlerde yaşıyoruz'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Günlük'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Günlük').first);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.textContaining('seçildi'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('3/6 seçildi', findRichText: true), findsNothing);
    expect(find.textContaining('3/6 seçildi'), findsOneWidget);
  });
}
