import 'package:atcha/design/design.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/dates/presentation/ideas/idea_cards.dart';
import 'package:atcha/features/dates/presentation/plans/plan_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'continuation19_ui_test.dart' show capture;

void main() {
  for (final theme in AtchaThemeVariant.values) {
    testWidgets('date list/detail/plan keep themed artwork ${theme.name}', (
      tester,
    ) async {
      final theatre = DateIdea.fromJson(const {
        'id': 'di_matine_sohbeti',
        'title': {'tr': 'Gündüz tiyatrosu'},
        'body': {
          'tr':
              'Gündüz bir oyun seçin, çıkınca aklınızda kalan sahneyi konuşun.',
        },
        'tags': ['disarida', 'kultur', 'orta_butce'],
        'budget': 2,
        'art': 'theatre',
        'minutes': 150,
      });
      final craft = DateIdea.fromJson(const {
        'id': 'di_renk',
        'title': {'tr': 'Birlikte renk denemesi'},
        'body': {'tr': 'İki renk seçip küçük bir şey boyayın.'},
        'tags': ['evde', 'dusuk_butce'],
        'art': 'craft',
        'minutes': 30,
      });
      final ideas = FakeDateIdeasRepository(ideas: [theatre, craft]);
      final kit = PlayKit(ideas: ideas);
      await pumpScreen(
        tester,
        const DateIdeasScreen(),
        overrides: await kit.overrides(),
        variant: theme,
        captureBoundary: true,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Hepsi'), findsOneWidget);
      expect(find.text('Kaydedilenler'), findsOneWidget);
      expect(find.byType(IdeaPlate), findsWidgets);
      await capture(tester, 'date-list-${theme.name}');
      await tester.scrollUntilVisible(
        find.text('Birlikte renk denemesi'),
        280,
        scrollable: find.byType(Scrollable).first,
      );
      await capture(tester, 'date-craft-${theme.name}');
      await tester.scrollUntilVisible(
        find.text('Gündüz tiyatrosu'),
        -280,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Gündüz tiyatrosu').first);
      await tester.pumpAndSettle();
      expect(find.byType(IdeaPlate), findsWidgets);
      await capture(tester, 'date-detail-${theme.name}');
      expect(tester.takeException(), isNull);
      ideas.plans[theatre.id] = DatePlan(
        planId: 'p_theatre',
        ideaId: theatre.id,
        venue: 'Tiyatro',
        date: DateTime(2026, 10, 12),
        when: PlanWhen.date,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpScreen(
        tester,
        const PlanScreen(key: ValueKey('plan'), planId: 'p_theatre'),
        overrides: await kit.overrides(),
        variant: theme,
        captureBoundary: true,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      // The plan's idea is a paper-cut object of its own hue.
      expect(find.byType(AtObject), findsOneWidget);
      await capture(tester, 'date-plan-${theme.name}');
      expect(tester.takeException(), isNull);
    });
  }
}
