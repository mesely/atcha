import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/guides/presentation/guide_providers.dart';
import 'package:atcha/features/guides/presentation/guides_screen.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/hub/theme_providers.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:atcha/features/settings/presentation/profile_screen.dart';
import 'package:atcha/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import '../settings/account_test.dart' show AccountKit;
import 'continuation19_ui_test.dart' show capture;

void main() {
  for (final theme in AtchaThemeVariant.values) {
    testWidgets(
      'settings and photo viewer ${theme.name} retain compact controls',
      (tester) async {
        final kit = AccountKit();
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: await kit.overrides(),
            child: const SettingsScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.text('Konular ve tercihler'), findsOneWidget);
        expect(
          tester.getBottomLeft(find.text('Konular ve tercihler')).dy,
          lessThan(AtchaDevice.standard.size.height),
        );
        expect(find.text("Widget'ta isim göster"), findsNothing);
        await capture(tester, 'settings-${theme.name}');
        // The couple's card opens the profile; the photo is edited there.
        expect(find.byKey(const ValueKey('settings-profile')), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: await kit.overrides(),
            child: const ProfileScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.tap(find.byKey(const ValueKey('settings-edit-photo')));
        await tester.pumpAndSettle();
        expect(find.text('Fotoğrafı değiştir'), findsOneWidget);
        expect(kit.avatars.uploaded, isEmpty);
        await capture(tester, 'photo-viewer-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('game prestart ${theme.name} full mixed row opens selection', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: await PlayKit().overrides(),
          child: const GameScreen(gameTypeId: 'predict'),
        ),
        variant: theme,
        captureBoundary: true,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Konu'), findsOneWidget);
      expect(find.textContaining('isteğe bağlı'), findsNothing);
      await capture(tester, 'prestart-${theme.name}');
      await tester.ensureVisible(find.text('Karışık'));
      // The row may sit under the fold: lay the page out where it scrolled.
      await tester.pump();
      await tester.tap(find.text('Karışık'));
      await tester.pump();
      expect(find.text('Derin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'topic and journey primary images ${theme.name} are distinct and fill panels',
      (tester) async {
        final catalog = PackCatalog.fromJson({
          'packs': [
            for (final e in [
              ('derin', 'Derin'),
              ('iletisim', 'İletişim'),
              ('gunluk', 'Günlük'),
            ])
              {
                'id': e.$1,
                'title': {'tr': e.$2},
                'question_count': 12,
                'games': [],
              },
          ],
        });
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit().overrides(),
              packCatalogProvider.overrideWith((ref) async => catalog),
            ],
            child: const ThemesScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.byType(TopicMedal), findsNWidgets(3));
        await capture(tester, 'topics-${theme.name}');
        final guides = GuideCatalog.fromJson({
          'guides': [
            for (final e in [
              ('g_uc_guzel_sey', 'Üç güzel şey'),
              ('g_gunun_sonunda', 'Günün sonunda'),
              ('g_ilk_zamanlar', 'İlk zamanlar'),
            ])
              {
                'id': e.$1,
                'title': {'tr': e.$2},
                'category': 'conversation',
                'minutes': 5,
                'intro': {},
                'subtitle': {},
              },
          ],
        });
        await pumpScreen(
          tester,
          ProviderScope(
            key: const ValueKey('journeys'),
            overrides: [
              ...await PlayKit().overrides(),
              guideCatalogProvider.overrideWith((ref) async => guides),
            ],
            child: const GuidesScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.byType(GuideArt), findsWidgets);
        await capture(tester, 'journeys-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
