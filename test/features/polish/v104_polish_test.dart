import 'package:atcha/app/top_actions.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/atolye/atolye.dart' show AtObject;
import 'package:atcha/design/tokens.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/inbox/presentation/inbox_providers.dart';
import 'package:atcha/features/personalization/personalization_screen.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/presentation/hub/hub_cards.dart';
import 'package:atcha/features/play/presentation/hub/theme_providers.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_session_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

PackCatalog catalog() => PackCatalog.fromJson({
  'packs': [
    for (final entry in [
      ('gunluk', 'Günlük'),
      ('para', 'Para'),
      ('aile', 'Aile'),
    ])
      {
        'id': entry.$1,
        'title': {'tr': entry.$2},
        'question_count': 12,
        'games': [
          {'id': 'predict', 'question_count': 12},
        ],
      },
    const {
      'id': 'empty',
      'title': {'tr': 'Boş konu'},
      'question_count': 0,
      'guide_count': 0,
    },
  ],
});

class _Session extends SessionController {
  @override
  Future<SessionSnapshot?> build() async => TestSessions.connected();
}

void main() {
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('topic art and centered filters ${variant.name}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            packCatalogProvider.overrideWith((ref) async => catalog()),
          ],
          child: const ThemesScreen(),
        ),
        variant: variant,
        device: AtchaDevice.standard.withHeight(1300),
        forGolden: true,
      );
      await tester.pump();
      await settleImages(tester, finishArtFade: true);
      expect(find.text('Boş konu'), findsNothing);
      expect(find.text('Hafif'), findsNothing);
      expect(find.byType(TopicMedal), findsNWidgets(3));
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/topics_${variant.name}.png'),
      );
      // The filter button opens a sheet; "Oyunlar" narrows the topics.
      await tester.tap(find.byKey(const ValueKey('themes-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oyunlar'));
      await tester.pumpAndSettle();
      await settleImages(tester, finishArtFade: true);
      expect(find.text('Günlük'), findsNothing);
      expect(tester.takeException(), isNull);
      debugDisableShadows = true;
    });
  }
  testWidgets('size gore choices remain usable with large text', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          relationshipPreferencesProvider.overrideWith(
            (ref) async => {
              'stage': 'building',
              'interests': ['gunluk'],
            },
          ),
          packCatalogProvider.overrideWith((ref) async => catalog()),
        ],
        child: const PersonalizationScreen(),
      ),
      textScale: 2,
      device: const AtchaDevice(
        name: 'compact',
        size: Size(320, 2300),
        padding: EdgeInsets.zero,
      ),
    );
    await tester.pump();
    await settleImages(tester, finishArtFade: true);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/personalization_text2x.png'),
    );
  });
  testWidgets('bell left and profile right stay inside screen edges', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Session.new),
          inboxUnreadProvider.overrideWith((ref) async => 3),
        ],
        child: const Scaffold(
          body: Padding(
            padding: EdgeInsets.fromLTRB(24, 56, 24, 0),
            child: TodayTopRow(),
          ),
        ),
      ),
    );
    await tester.pump();
    final bell = tester.getRect(find.byKey(const ValueKey('top-actions-bell')));
    final profile = tester.getRect(
      find.byKey(const ValueKey('top-actions-avatars')),
    );
    expect(bell.left, greaterThanOrEqualTo(24));
    expect(profile.right, lessThanOrEqualTo(393 - 24));
    expect(bell.center.dx, lessThan(profile.center.dx));
    expect(tester.takeException(), isNull);
  });
  testWidgets('journey cover appears before opening and card grows at 2x', (
    tester,
  ) async {
    final guide = GuideSummary.fromJson(const {
      'id': 'g_v103_once_anla',
      'category': 'communication',
      'title': {'tr': 'Önce birbirimizi anlayalım'},
      'subtitle': {'tr': 'Kısa bir sohbetle aynı yerden başlayın.'},
      'minutes': 10,
      'step_count': 4,
    });
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GuideCard(guide: guide, onPressed: () {}),
          ),
        ),
      ),
      device: AtchaDevice.small.withHeight(1200),
      textScale: 2,
      forGolden: true,
    );
    await settleImages(tester, finishArtFade: true);
    // The journey's paper-cut object is stuck on the card's corner.
    expect(find.byType(AtObject), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/journey_text2x.png'),
    );
    debugDisableShadows = true;
  });
}
