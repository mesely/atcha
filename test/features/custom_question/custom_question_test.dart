import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/custom_question/domain/custom_question.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';

void main() {
  group('AskDraft mirrors ask_partner', () {
    test('cleans the way the server stores it', () {
      const d = AskDraft(prompt: '  Bu hafta seni en çok\nne\t mutlu etti?  ');
      expect(d.cleanedPrompt, 'Bu hafta seni en çok ne mutlu etti?');
      expect(d.isValid, isTrue);
      expect(d.toParams('k'), {
        'p_prompt': 'Bu hafta seni en çok ne mutlu etti?',
        'p_format': 'text',
        'p_options': null,
        'p_client_id': 'k',
      });
    });

    test('length, markup and option rules', () {
      AskProblem? p(
        String prompt, [
        AskFormat f = AskFormat.text,
        List<String> o = const [],
      ]) => AskDraft(prompt: prompt, format: f, options: o).problem;
      expect(p('hi'), AskProblem.promptTooShort);
      expect(p('   \n  '), AskProblem.promptTooShort);
      expect(p('ş' * 200), isNull, reason: 'characters, not bytes');
      expect(p('x' * 201), AskProblem.promptTooLong);
      expect(p('Sence <b>ben</b>?'), AskProblem.markup);
      expect(
        p('Hangisi?', AskFormat.choice, ['Tek']),
        AskProblem.tooFewOptions,
      );
      expect(
        p('Hangisi?', AskFormat.choice, ['a', 'b', 'c', 'd', 'e']),
        AskProblem.tooManyOptions,
      );
      expect(
        p('Hangisi?', AskFormat.binary, ['a', 'b', 'c']),
        AskProblem.tooManyOptions,
      );
      expect(
        p('Hangisi?', AskFormat.choice, ['Deniz', '  ']),
        AskProblem.optionEmpty,
      );
      expect(
        p('Hangisi?', AskFormat.choice, ['Deniz', 'x' * 61]),
        AskProblem.optionTooLong,
      );
      expect(
        p('Hangisi?', AskFormat.choice, ['Deniz', '<i>Dağ</i>']),
        AskProblem.markup,
      );
      expect(
        p('Hangisi?', AskFormat.choice, ['Deniz', 'deniz']),
        AskProblem.duplicateOptions,
      );
      expect(p('Hangisi?', AskFormat.binary, ['Deniz', 'Dağ']), isNull);
      expect(
        const AskDraft(
          prompt: 'Hangisi?',
          format: AskFormat.choice,
          options: [' Deniz ', 'Dağ'],
        ).toParams('k')['p_options'],
        ['Deniz', 'Dağ'],
      );
    });
  });

  test('AskResult and AskedQuestion parse the RPC shapes', () {
    final r = AskResult.fromJson(const {'activity_id': 'a', 'item_id': 'i'});
    expect((r.activityId, r.itemId), ('a', 'i'));
    final q = AskedQuestion.fromJson(const {
      'id': 'act-1',
      'kind': 'custom',
      'created_by_me': false,
      'created_at': '2026-10-02T10:00:00Z',
      'completed_at': null,
      'item': {
        'id': 'item-1',
        'prompt': {'tr': 'Hangisi?', 'en': 'Hangisi?'},
        'format': 'choice',
        'options': [
          {
            'id': 'a',
            'label': {'tr': 'Deniz', 'en': 'Deniz'},
          },
          {
            'id': 'b',
            'label': {'tr': 'Dağ', 'en': 'Dağ'},
          },
        ],
        'my_answered': false,
        'partner_answered': true,
        'revealed': false,
      },
    });
    expect(q.activityId, 'act-1');
    expect(q.item.id, 'item-1');
    expect(q.item.activityId, 'act-1');
    expect(q.item.format, AnswerFormat.choice);
    expect(q.askedByMe, isFalse);
    expect(q.yourTurn, isTrue);
    expect(q.revealed, isFalse);
  });

  test(
    'FakeCustomQuestionRepository: premium, rules, rate limit, idempotency',
    () async {
      final repo = FakeCustomQuestionRepository(premium: false);
      await expectLater(
        repo.ask(const AskDraft(prompt: 'Bugün nasılsın?'), clientId: 'k0'),
        throwsA(const BackendFailure(BackendCode.premiumRequired)),
      );
      repo.premium = true;
      final first = await repo.ask(
        const AskDraft(prompt: 'Bugün nasılsın?'),
        clientId: 'k1',
      );
      expect(
        (await repo.ask(
          const AskDraft(prompt: 'Başka?'),
          clientId: 'k1',
        )).itemId,
        first.itemId,
      );
      await expectLater(
        repo.ask(const AskDraft(prompt: 'x'), clientId: 'k2'),
        throwsA(const BackendFailure(BackendCode.invalidRequest)),
      );
      for (var i = 0; i < askPerDay - 1; i++) {
        await repo.ask(AskDraft(prompt: 'Soru $i?'), clientId: 'n$i');
      }
      await expectLater(
        repo.ask(const AskDraft(prompt: 'Bir tane daha?'), clientId: 'over'),
        throwsA(const BackendFailure(BackendCode.rateLimited)),
      );
    },
  );
}
