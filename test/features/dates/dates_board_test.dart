@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/dates/data/important_dates_repository.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/dates/presentation/ideas/idea_cards.dart';
import 'package:atcha/features/dates/presentation/important_dates_screen.dart';
import 'package:atcha/features/dates/presentation/plans/plan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_space_repositories.dart';
import '../../fakes/play_showcase.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// The date screens in the board's language: Buluşma fikirleri, an idea on
/// its paper sheet, the plan editor, "Planınız", the important days and their
/// sheet. Goldens: `test/features/dates/goldens/dates_<name>.png`.
void main() {
  Future<void> golden(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/dates_$name.png'),
  ).whenComplete(() => debugDisableShadows = true);

  /// The whole screen, a sheet over a page included ([boardShot] takes the
  /// page's own layer only).
  Future<void> screenShot(WidgetTester tester, String name) async {
    final dir = Platform.environment['ATOLYE_SHOTS'];
    if (dir == null || dir.isEmpty) return;
    await tester.runAsync(() async {
      final view = tester.binding.renderViews.first;
      final layer = view.debugLayer! as OffsetLayer;
      final image = await layer.toImage(view.paintBounds, pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(dir).createSync(recursive: true);
      File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  PlayKit kit({bool premium = false}) {
    final ideas = FakeDateIdeasRepository(
      ideas: PlayShowcase.dateIdeas(premium: premium),
      saved: {'di_evde_sinema', 'di_park_piknigi'},
    );
    ideas.plans['di_gun_batimi_yuruyusu'] = DatePlan(
      planId: 'p-1',
      ideaId: 'di_gun_batimi_yuruyusu',
      venue: 'Moda sahili',
      when: PlanWhen.date,
      date: DateTime(2030, 10, 17),
    );
    return PlayKit(ideas: ideas, premium: premium);
  }

  Future<void> pumpIdeas(
    WidgetTester tester, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
    double height = 1900,
    bool premium = false,
  }) async {
    await pumpPlay(
      tester,
      kit(premium: premium),
      const DateIdeasScreen(),
      variant: variant,
      textScale: textScale,
      device: device.withHeight(height),
      forGolden: true,
    );
    await settle(tester);
  }

  testWidgets('ideas', (tester) async {
    await pumpIdeas(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-ideas');
    await golden('ideas');
  });

  testWidgets('ideas, the daylight look', (tester) async {
    await pumpIdeas(tester, variant: AtchaThemeVariant.yellow);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-ideas-sun');
    await golden('ideas_sun');
  });

  testWidgets('ideas at 2x text on a small phone', (tester) async {
    await pumpIdeas(
      tester,
      textScale: 2,
      device: AtchaDevice.small,
      height: 3200,
    );
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-ideas-2x');
    debugDisableShadows = true;
  });

  testWidgets('ideas, further down: the Atcha+ invitation', (tester) async {
    await pumpIdeas(tester, height: 1000);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2600));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-ideas-locked');
    debugDisableShadows = true;
  });

  testWidgets('ideas filtered: a note when nothing fits', (tester) async {
    await pumpIdeas(tester, height: 1000);
    for (final facet in ['Uzak mesafe', 'Ücretsiz', 'Yemek']) {
      await tester.ensureVisible(find.text(facet));
      await tester.pump();
      await tester.tap(find.text(facet));
      await tester.pump();
    }
    await settle(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-ideas-none');
    debugDisableShadows = true;
  });

  /// The plate of an idea (not its plan card).
  Future<void> openIdea(WidgetTester tester, String title) async {
    final tile = find.widgetWithText(IdeaTile, title).first;
    await tester.ensureVisible(tile);
    await tester.pump();
    await tester.tap(tile);
    await settle(tester);
  }

  Future<void> openFeatured(WidgetTester tester) async {
    await tester.tap(find.byType(IdeaFeatureCard));
    await settle(tester);
  }

  testWidgets('an idea on its paper sheet', (tester) async {
    await pumpIdeas(tester, height: 1000, premium: true);
    await openIdea(tester, 'Gün batımı yürüyüşü');
    expect(tester.takeException(), isNull);
    await screenShot(tester, 'dates-idea-sheet');
    await golden('idea_sheet');
  });

  testWidgets('an idea on its paper sheet, the daylight look', (tester) async {
    await pumpIdeas(
      tester,
      variant: AtchaThemeVariant.yellow,
      height: 1000,
      premium: true,
    );
    await openIdea(tester, 'Gün batımı yürüyüşü');
    expect(tester.takeException(), isNull);
    await screenShot(tester, 'dates-idea-sheet-sun');
    debugDisableShadows = true;
  });

  testWidgets('an idea sheet at 2x text', (tester) async {
    await pumpIdeas(
      tester,
      textScale: 2,
      device: AtchaDevice.small,
      height: 1300,
      premium: true,
    );
    await openFeatured(tester);
    expect(tester.takeException(), isNull);
    await screenShot(tester, 'dates-idea-sheet-2x');
    debugDisableShadows = true;
  });

  testWidgets('the plan editor', (tester) async {
    await pumpIdeas(tester, height: 1100, premium: true);
    await openIdea(tester, 'Evde sinema gecesi');
    await tester.ensureVisible(find.text('Planlayın'));
    await tester.tap(find.text('Planlayın'));
    await settle(tester);
    await tester.tap(find.text('Bu hafta sonu'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await screenShot(tester, 'dates-plan-editor');
    await golden('plan_editor');
  });

  Future<void> pumpPlan(
    WidgetTester tester, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
  }) async {
    await pumpPlay(
      tester,
      kit(),
      const PlanScreen(planId: 'p-1'),
      variant: variant,
      textScale: textScale,
      device: device,
      forGolden: true,
    );
    await settle(tester);
  }

  testWidgets('our plan', (tester) async {
    await pumpPlan(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-plan');
    await golden('plan');
  });

  testWidgets('our plan, the daylight look', (tester) async {
    await pumpPlan(tester, variant: AtchaThemeVariant.yellow);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-plan-sun');
    debugDisableShadows = true;
  });

  testWidgets('our plan at 2x text on a small phone', (tester) async {
    await pumpPlan(tester, textScale: 2, device: AtchaDevice.small);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-plan-2x');
    debugDisableShadows = true;
  });

  Future<void> pumpDates(
    WidgetTester tester, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
    double height = 1500,
  }) async {
    final dates = FakeImportantDatesRepository([
      ImportantDate(
        id: 'd1',
        title: 'Hilal doğum günü',
        date: DateTime(1997, 10, 20),
        kind: DateKind.birthday,
      ),
      ImportantDate(
        id: 'd2',
        title: 'İlk buluşmamız',
        date: DateTime(2023, 3, 2),
        kind: DateKind.anniversary,
      ),
      ImportantDate(
        id: 'd3',
        title: 'Taşınma günü',
        date: DateTime(2026, 8),
        recurring: false,
      ),
      ImportantDate(
        id: 'd4',
        title: 'Konser biletleri',
        date: DateTime(2026, 10, 28),
        recurring: false,
      ),
    ]);
    final base = kit();
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          ...await base.overrides(),
          importantDatesRepositoryProvider.overrideWithValue(dates),
        ],
        child: const ImportantDatesScreen(),
      ),
      variant: variant,
      textScale: textScale,
      device: device.withHeight(height),
      forGolden: true,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settle(tester);
  }

  testWidgets('important days', (tester) async {
    await pumpDates(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-days');
    await golden('days');
  });

  testWidgets('important days, the daylight look', (tester) async {
    await pumpDates(tester, variant: AtchaThemeVariant.yellow);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-days-sun');
    await golden('days_sun');
  });

  testWidgets('important days at 2x text on a small phone', (tester) async {
    await pumpDates(
      tester,
      textScale: 2,
      device: AtchaDevice.small,
      height: 2600,
    );
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'dates-days-2x');
    debugDisableShadows = true;
  });

  testWidgets('the important day sheet', (tester) async {
    await pumpDates(tester, height: 1100);
    await tester.tap(find.text('Gün ekle'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).last, 'İlk tatilimiz');
    await settle(tester);
    expect(tester.takeException(), isNull);
    await screenShot(tester, 'dates-day-sheet');
    await golden('day_sheet');
  });

  testWidgets('the important day sheet at 2x text', (tester) async {
    await pumpDates(
      tester,
      textScale: 2,
      device: AtchaDevice.small,
      height: 1500,
    );
    await tester.tap(find.text('Gün ekle'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await screenShot(tester, 'dates-day-sheet-2x');
    debugDisableShadows = true;
  });
}
