import 'package:atcha/features/couple/domain/connected_moment_rule.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/dates/presentation/ideas/date_ideas_controller.dart';
import 'package:atcha/features/memories/presentation/plan_memory_import.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/us/domain/milestones.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Settings/relationship surfaces share Biz day count including DST and day one', () {
    for (final now in [
      DateTime(2026, 10, 24, 23),
      DateTime(2026, 10, 26, 0, 30),
    ]) {
      final start = DateTime(2026, 10, 24, 15);
      expect(
        coupleClock(today: now, relationshipStart: start).dayNumber,
        daysTogether(start, now),
      );
    }
    expect(daysTogether(DateTime(2026, 10, 24), DateTime(2026, 10, 24, 23)), 1);
    expect(daysTogether(DateTime(2026, 10, 26), DateTime(2026, 10, 24)), 0);
  });
  const idea = DateIdea(
    id: 'di_ters_playlist',
    title: LocalizedText({'tr': 'Üç şarkı'}),
    body: LocalizedText({}),
    tags: {IdeaTag.evde, IdeaTag.dusukButce, IdeaTag.romantik},
  );
  test(
    'exclusive budget, independent AND, intentionally multi-select places',
    () {
      final selected = toggleIdeaFacet({
        IdeaTag.dusukButce,
        IdeaTag.evde,
      }, IdeaTag.ortaButce);
      expect(selected, {IdeaTag.ortaButce, IdeaTag.evde});
      expect(ideaMatches(idea, selected), false);
      expect(
        ideaMatches(idea, {IdeaTag.dusukButce, IdeaTag.evde, IdeaTag.romantik}),
        true,
      );
      expect(
        ideaMatches(idea, {IdeaTag.dusukButce, IdeaTag.evde, IdeaTag.yemek}),
        false,
      );
      expect(ideaMatches(idea, {IdeaTag.evde, IdeaTag.disarida}), true);
    },
  );
  test(
    'plan import is editable prefill, broad window never invents a date',
    () {
      final day = DateTime(2026, 10, 10);
      final draft = memoryFromPlan(
        idea,
        DatePlan(
          planId: 'p',
          ideaId: idea.id,
          venue: 'Bahçe',
          date: day,
          when: PlanWhen.date,
        ),
        'tr',
        DateTime(2026, 10, 11),
      );
      expect(draft.title, 'Üç şarkı');
      expect(draft.happenedOn, day);
      expect(draft.locationLabel, 'Bahçe');
      expect(draft.category.name, 'date');
      final changed = draft.copyWith(
        title: 'Yeni başlık',
        locationLabel: 'Ev',
        happenedOn: DateTime(2026, 10, 9),
      );
      expect(changed.isValid, true);
      expect(changed.title, 'Yeni başlık');
      final broad = memoryFromPlan(
        idea,
        DatePlan(
          planId: 'p',
          ideaId: idea.id,
          when: PlanWhen.thisWeek,
          windowStart: day,
        ),
        'tr',
        DateTime(2026, 10, 11),
      );
      expect(broad.happenedOn, DateTime(2026, 10, 11));
    },
  );
}
