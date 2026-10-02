import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/guides/data/guides_repository.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../fakes/fake_guides_repository.dart';

void main() {
  group('GuideCatalog.fromJson', () {
    test('parses metadata and counts; locked premium guides stay listed', () {
      final c = GuideFixtures.catalog();
      expect(c.isPremium, isFalse);
      expect(c.guides, hasLength(3));
      final first = c.guide('g_uc_guzel_sey')!;
      expect(first.title.resolve('tr'), 'Üç güzel şey');
      expect(first.title.resolve('en'), 'Three good things');
      expect(first.category, GuideCategory.appreciation);
      expect(first.minutes, 5);
      expect(first.art, 'sparkles');
      expect(first.stepCount, 4);
      expect(first.answerCount, 1);
      expect(first.locked, isFalse);
      final repair = c.guide('g_tartismadan_sonra')!;
      expect(repair.isPremium, isTrue);
      expect(repair.locked, isTrue);
      expect(c.inCategory(GuideCategory.ritual).map((g) => g.id), [
        'g_gunun_sonunda',
      ]);
      expect(c.forPack('romantik'), hasLength(3));
      expect(
        GuideFixtures.catalog(premium: true)
            .guide('g_tartismadan_sonra')!
            .locked,
        isFalse,
      );
    });

    test('tolerates missing fields and unknown categories', () {
      final g = GuideSummary.fromJson(const {
        'id': 'g_x',
        'category': 'astrology',
      });
      expect(g.category, GuideCategory.conversation);
      expect(g.minutes, 0);
      expect(g.art, '');
      expect(g.activeSessionId, isNull);
      expect(GuideCatalog.fromJson(const {}).guides, isEmpty);
    });
  });

  group('GuideStep.fromJson', () {
    test('reads every step kind; unknown kinds are skipped', () {
      final g = Guide.fromJson({
        ...GuideFixtures.summaryJson(),
        'steps': [
          ...GuideFixtures.stepsJson(),
          const {
            'kind': 'hologram',
            'body': {'tr': 'x'},
          },
          const {
            'kind': 'answer',
            'prompt': {'tr': 'Hangisi?', 'en': 'Which?'},
            'format': 'scale',
            'scale_labels': {
              'min': {'tr': 'Az', 'en': 'Low'},
              'max': {'tr': 'Çok', 'en': 'High'},
            },
          },
        ],
      });
      expect(g.steps.map((s) => s.runtimeType), [
        ReadStep,
        TogetherStep,
        AnswerStep,
        AnswerStep,
      ]);
      final read = g.steps[0] as ReadStep;
      expect(read.title!.resolve('tr'), 'Nasıl işler?');
      final together = g.steps[1] as TogetherStep;
      expect(together.timer, const Duration(minutes: 2));
      final answer = g.steps[2] as AnswerStep;
      expect(answer.format, AnswerFormat.text);
      expect(answer.itemId, isNull, reason: 'catalog steps carry no item');
      final scale = g.steps[3] as AnswerStep;
      expect(
        scale.position,
        4,
        reason: 'falls back to the index when position is missing',
      );
      expect(scale.scaleMax!.resolve('en'), 'High');
    });
  });

  group('GuideSession.fromJson', () {
    test('items behave like a round; answer steps map to their items', () {
      final s = GuideFixtures.session(myAnswered: true);
      expect(s.id, 'guide-act-1');
      expect(s.guideId, 'g_uc_guzel_sey');
      expect(s.title.resolve('tr'), 'Üç güzel şey');
      expect(s.art, 'sparkles');
      expect(s.completed, isFalse);
      final answer = s.steps.whereType<AnswerStep>().single;
      expect(answer.itemId, 'guide-item-1');
      final item = s.itemFor(answer)!;
      expect(item.status.myAnswered, isTrue);
      expect(
        item.presentation,
        isNull,
        reason: 'guide items carry no daily presentation',
      );
      expect(sessionPhase(s.session, const {}), SessionPhase.waiting);
      final done = GuideFixtures.session(
        myAnswered: true,
        partnerAnswered: true,
      );
      expect(done.completed, isTrue);
      expect(sessionPhase(done.session, const {}), SessionPhase.results);
    });

    test('summary rows of list_sessions(guide)', () {
      final s = GuideSessionSummary.fromJson(const {
        'id': 'a1',
        'kind': 'guide',
        'guide_id': 'g_uc_guzel_sey',
        'guide': {
          'title': {'tr': 'Üç güzel şey'},
          'art': 'sparkles',
          'category': 'appreciation',
          'minutes': 5,
        },
        'total': 2,
        'my_answered': 1,
        'partner_answered': 2,
        'created_at': '2026-10-02T18:00:00Z',
        'completed_at': null,
      });
      expect(s.yourTurn, isTrue);
      expect(s.art, 'sparkles');
      expect(s.category, GuideCategory.appreciation);
    });
  });

  group('FakeGuidesRepository', () {
    test('mirrors the gates and the idempotent start', () async {
      final repo = FakeGuidesRepository();
      await expectLater(
        repo.fetchGuide('g_tartismadan_sonra'),
        throwsA(const BackendFailure(BackendCode.premiumRequired)),
      );
      final a = await repo.startGuide(
        guideId: 'g_uc_guzel_sey',
        clientId: 'k1',
      );
      repo.nextActivityId = 'another';
      expect(
        await repo.startGuide(guideId: 'g_uc_guzel_sey', clientId: 'k1'),
        a,
      );
      await expectLater(
        repo.fetchSession('missing'),
        throwsA(const BackendFailure(BackendCode.notFound)),
      );
    });
  });

  test('a non-UUID session id is not found, without a request', () async {
    final client = SupabaseClient('http://127.0.0.1:9', 'anon');
    addTearDown(client.dispose);
    await expectLater(
      SupabaseGuidesRepository(client).fetchSession('not-a-uuid'),
      throwsA(const BackendFailure(BackendCode.notFound)),
    );
  });
}
