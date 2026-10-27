// What 1.1 took out of the product, and the guards that keep it out.
//
// "Tahmin Et" (guessing your partner's answer) is gone: no prompt asks for a
// guess, nothing scores one, no screen, route, string or notification speaks
// of one. Rows written while it existed are history and must still read.
//
// What this file does NOT forbid (on purpose, each checked below or in its own
// feature's tests):
//  * the game family `predict`, "Ne Kadar Benziyoruz?": both of you answer for
//    yourselves and see the answers side by side. Its internal name is old.
//  * Haftanın Sıralama Oyunu: you put a list of public things (films by year,
//    a Top 10) in order and see the real order. Nobody is asked what the other
//    answered. The server still stores that week as `predict`.
//  * Bizim Quizimiz: "what did you say to that question?" about an answer one
//    of you gave earlier, with a key. It is a memory quiz, not a guess made
//    before the reveal.
import 'dart:convert';
import 'dart:io';

import 'package:atcha/app/router.dart';
import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/insights/domain/insights_overview.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/domain/play_catalog.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:atcha/features/question/domain/pending_answer.dart';
import 'package:atcha/features/saved/domain/saved_item.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/us/domain/insight_facts.dart';
import 'package:atcha/features/us/domain/month_insights.dart';
import 'package:atcha/features/weekly_game/weekly_game_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_session_repository.dart';

/// The words of the removed mechanic, in both UI languages.
final _guessWords = RegExp('tahmin|predict|guess', caseSensitive: false);

/// UI strings that may use those words in another sense, with the reason.
/// Empty on purpose: add an entry only with a sentence that says why the word
/// is not about guessing the partner (for example "tahmini süre", an
/// estimate).
const _allowedStrings = <String, String>{};

Map<String, String> _arb(String locale) {
  final raw = jsonDecode(
    File('lib/l10n/app_$locale.arb').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final e in raw.entries)
      if (!e.key.startsWith('@') && e.value is String)
        e.key: e.value! as String,
  };
}

/// Every route template of the app, parents joined to children.
Iterable<String> _routeTemplates(
  Iterable<RouteBase> routes,
  String parent,
) sync* {
  for (final r in routes) {
    final path = r is GoRoute
        ? (r.path.startsWith('/') ? r.path : '$parent/${r.path}')
        : parent;
    if (r is GoRoute) yield path;
    yield* _routeTemplates(r.routes, path);
  }
}

void main() {
  group('no string speaks of guessing the partner', () {
    for (final locale in ['tr', 'en']) {
      test('app_$locale.arb', () {
        final offenders = {
          for (final e in _arb(locale).entries)
            if (_guessWords.hasMatch(e.value) &&
                !_allowedStrings.containsKey(e.key))
              e.key: e.value,
        };
        expect(
          offenders,
          isEmpty,
          reason:
              'Tahmin Et was removed in 1.1. If a string uses the word in '
              'another sense, add its key to _allowedStrings with the reason.',
        );
      });
    }

    test('the allowlist only lists keys that exist and need it', () {
      final tr = _arb('tr');
      final en = _arb('en');
      for (final key in _allowedStrings.keys) {
        expect(
          _guessWords.hasMatch('${tr[key]} ${en[key]}'),
          isTrue,
          reason: '$key no longer uses the word: drop it from the allowlist',
        );
      }
    });

    test('the retired wording is not hiding under other keys', () {
      // Wording of the removed result, prompts and CTAs, however the key is
      // spelled: none of it is left in Turkish.
      final tr = _arb('tr').values.join('\n').toLowerCase();
      for (final phrase in [
        'tahminin',
        'bildin!',
        'farklı tahmin',
        'ne yazdı, tahmin',
        'tam isabet',
      ]) {
        expect(tr.contains(phrase), isFalse, reason: phrase);
      }
    });
  });

  test('the router has no route about guessing', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    // Built exactly as the app builds it; only storage and session are fakes.
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionRepositoryProvider.overrideWithValue(
          FakeSessionRepository(TestSessions.connected()),
        ),
      ],
    );
    addTearDown(container.dispose);
    final templates = _routeTemplates(
      container.read(routerProvider).configuration.routes,
      '',
    ).toList();
    expect(templates, isNotEmpty);
    expect(templates, contains(Routes.weeklyGame));
    for (final path in templates) {
      expect(_guessWords.hasMatch(path), isFalse, reason: path);
    }
    // The route names the code uses are not about it either.
    expect(_guessWords.hasMatch(Routes.weeklyGame), isFalse);
    expect(_guessWords.hasMatch(Routes.duel), isFalse);
  });

  group('the weekly game never rotates into guessing the partner', () {
    test('the three games of the rotation, whatever the server calls them', () {
      expect(WeeklyKind.values.map((k) => k.name), [
        'duel',
        'ranking',
        'auction',
      ], reason: 'a fourth kind would need a product decision');
      // The server rotates duel → predict → auction (a name from before the
      // ranking game was renamed). Eight weeks of it, as the app reads them.
      const wire = ['duel', 'predict', 'auction'];
      final kinds = [
        for (var week = 0; week < 8; week++)
          WeeklyGame.fromJson(<String, Object?>{
            'week': DateTime.utc(2026, 10, 12 + 7 * week).toIso8601String(),
            'kind': wire[week % 3],
            'empty': true,
          }).kind,
      ];
      expect(kinds, [
        WeeklyKind.duel,
        WeeklyKind.ranking,
        WeeklyKind.auction,
        WeeklyKind.duel,
        WeeklyKind.ranking,
        WeeklyKind.auction,
        WeeklyKind.duel,
        WeeklyKind.ranking,
      ]);
    });

    test('anything else the server might say reads as the duel', () {
      for (final v in ['guess', 'prediction', 'tahmin', '', null, 3]) {
        expect(WeeklyKind.parse(v), WeeklyKind.duel, reason: '$v');
      }
    });

    test('the ranking game is about a public list, not the other answer', () {
      // Its payload is a list of public items with a real order (`truth`) and
      // each person's own order; nothing is a prediction of the other's.
      final json = <String, Object?>{
        'week': '2026-10-19',
        'kind': 'predict',
        'list': {
          'id': 'romantic_films',
          'title': {'tr': 'Aşk filmleri: hangisi ne zaman çıktı?'},
          'items': [
            for (var i = 1; i <= 3; i++)
              {
                'id': 'i0$i',
                'label': {'tr': 'Film $i'},
              },
          ],
        },
        'my_answer': {
          'order': ['i01', 'i02', 'i03'],
        },
        'partner_answered': true,
        'revealed': true,
        'result': {
          'truth': ['i03', 'i01', 'i02'],
          'scores': {
            'a': {'score': 80, 'exact': 0},
            'b': {'score': 90, 'exact': 1},
          },
          'answers': {
            'a': {
              'order': ['i01', 'i02', 'i03'],
            },
            'b': {
              'order': ['i03', 'i02', 'i01'],
            },
          },
        },
      };
      final game = WeeklyGame.fromJson(json);
      expect(game.kind, WeeklyKind.ranking);
      expect(game.result!.truth, ['i03', 'i01', 'i02']);
      expect(game.items.map((i) => i.id), ['i01', 'i02', 'i03']);
    });
  });

  group('rows written while partner guessing existed still read', () {
    test('an item that allowed a guess plays as an ordinary match item', () {
      final item = ActivityItem.fromJson(const {
        'id': 'item-old',
        'activity_id': 'act-old',
        'format': 'choice',
        'mode': 'predict',
        'allow_prediction': true,
        'presentation': 'prediction',
        'prompt': {'tr': 'Bir kafede ne söylersin?'},
        'options': [
          {
            'id': 'a',
            'label': {'tr': 'Kahve'},
          },
          {
            'id': 'b',
            'label': {'tr': 'Çay'},
          },
        ],
        'tone': 'light',
        'my_answered': true,
        'partner_answered': true,
        'revealed': true,
      });
      expect(item.mode, CompareMode.match);
      expect(item.options, hasLength(2));
      expect(item.status.revealed, isTrue);
    });

    test('an answer row with a prediction keeps its answer', () {
      for (final prediction in <Object?>[
        {'choice': 'b'},
        {'scale': 4},
        {'text': 'Sanırım Kadıköy.'},
        'garbage',
        42,
        null,
      ]) {
        final json = <String, Object?>{
          'item_id': 'i',
          'user_id': 'u',
          'value': {'choice': 'a'},
          'prediction': prediction,
          'updated_at': '2026-10-01T08:00:00Z',
        };
        final row = AnswerRecord.fromJson(json);
        expect(row.value, const ChoiceAnswer('a'), reason: '$prediction');
      }
    });

    test('a saved reveal with both predictions and a scored outcome', () {
      final saved = SavedItem.fromJson(const {
        'id': 's1',
        'item_id': 'i1',
        'kind': 'daily',
        'saved_at': '2026-10-02T08:00:00Z',
        'saved_by_me': true,
        'format': 'choice',
        'mode': 'predict',
        'allow_prediction': true,
        'prompt': {'tr': 'Hangisi?'},
        'options': [
          {
            'id': 'a',
            'label': {'tr': 'Bir'},
          },
        ],
        'mine': {
          'value': {'choice': 'a'},
          'prediction': {'choice': 'b'},
        },
        'partner': {
          'value': {'choice': 'b'},
          'prediction': {'choice': 'a'},
        },
        'outcome': {
          'same': false,
          'my_prediction': 'miss',
          'partner_prediction': 'pending',
          'my_prediction_similarity': 0.4,
          'partner_prediction_similarity': 0.2,
          'follow_up': {'tr': 'Bunu konuşalım mı?'},
        },
      });
      expect(saved.mine!.value, const ChoiceAnswer('a'));
      expect(saved.partner!.value, const ChoiceAnswer('b'));
      expect(saved.outcome!.same, isFalse);
      expect(saved.outcome!.followUp!.resolve('tr'), 'Bunu konuşalım mı?');
      expect(saved.item.mode, CompareMode.match);
    });

    test('a finished round with scored guesses reads as plain answers', () {
      final session = GameSession.fromJson(const {
        'id': 'act-old',
        'game_type_id': 'guess',
        'pack_id': 'eglenceli',
        'created_at': '2026-10-01T18:00:00Z',
        'completed_at': '2026-10-01T21:00:00Z',
        'created_by_me': true,
        'items': [
          {
            'id': 'it-0',
            'position': 0,
            'format': 'choice',
            'mode': 'predict',
            'allow_prediction': true,
            'target': 'partner',
            'prompt': {'tr': 'Partnerin ne yapar?'},
            'options': [
              {
                'id': 'a',
                'label': {'tr': 'Bir'},
              },
            ],
            'tone': 'light',
            'my_answered': true,
            'partner_answered': true,
            'revealed': true,
            'outcome': {
              'same': true,
              'my_prediction': 'hit',
              'partner_prediction': 'close',
            },
          },
        ],
      });
      expect(session.items, hasLength(1));
      expect(session.items.single.mode, CompareMode.match);
      expect(session.outcomes['it-0']!.same, isTrue);
    });

    test('catalog rows that still say predict are match families', () {
      final family = GameFamily.fromJson(const {
        'id': 'predict',
        'mode': 'predict',
        'title': {'tr': 'Ne Kadar Benziyoruz?'},
        'subtitle': {'tr': 'Yan yana görün.'},
        'packs': <Object?>[],
      });
      expect(family.mode, CompareMode.match);
      expect(family.title.resolve('tr'), 'Ne Kadar Benziyoruz?');
      final game = ThemeGame.fromJson(const {
        'id': 'predict',
        'title': {'tr': 'Ne Kadar Benziyoruz?'},
        'mode': 'predict',
      });
      expect(game.mode, CompareMode.match);
      expect(CompareMode.parse('predict'), CompareMode.match);
    });

    test('insights keep reading, and no sentence is about guesses', () {
      final overview = InsightsOverview.fromJson(const {
        'totals': {'answered_together': 30},
        'packs': [
          {
            'pack_id': 'gelecek',
            'title': {'tr': 'Gelecek'},
            'items_revealed': 12,
            'same': {'same': 4, 'total': 9},
            'predictions': {'hit': 3, 'close': 2, 'miss': 1},
          },
        ],
        'learned': {
          'count': 3,
          'prediction_misses': 2,
          'didnt_know': 1,
          'recent': [
            {
              'item_id': 'i',
              'prompt': {'tr': 'Soru'},
              'at': '2026-10-01T08:00:00Z',
              'source': 'prediction',
            },
            {
              'item_id': 'j',
              'prompt': {'tr': 'Soru 2'},
              'at': '2026-10-02T08:00:00Z',
              'source': 'reaction',
            },
          ],
        },
      });
      expect(overview.packs.single.sameTotal, 9);
      expect(overview.learned.count, 3);
      expect(overview.learned.recent.map((r) => r.source), [
        LearnedSource.other,
        LearnedSource.reaction,
      ]);

      final month = MonthInsights.fromJson(const {
        'month': '2026-10-01',
        'answered_together': 21,
        'games_completed': 3,
        'predictions': {'hits': 9, 'close': 2, 'surprises': 4},
      });
      expect(month.answeredTogether, 21);
      final facts = insightFacts(month);
      expect(facts.map((f) => f.runtimeType.toString()), [
        'AnsweredTogetherFact',
        'GamesCompletedFact',
      ]);
    });

    test('a draft and a queued answer from before still load', () async {
      SharedPreferences.setMockInitialValues({
        AnswerDraftStore.key('u1', 'i1'): jsonEncode({
          'value': {'text': 'yarım kalan'},
          'prediction': {'text': 'bir tahmin'},
          'note': 'not',
        }),
      });
      final store = AnswerDraftStore(await SharedPreferences.getInstance());
      final draft = store.read('u1', 'i1')!;
      expect(draft.value, const TextAnswer('yarım kalan'));
      expect(draft.note, 'not');

      final pending = PendingAnswer.fromOutbox(
        OutboxItem(
          id: 'ob-1',
          rpc: submitAnswerRpc,
          params: const {
            'p_item': 'i1',
            'p_value': {'text': 'merhaba'},
            'p_prediction': {'text': 'bir tahmin'},
            'p_client_id': 'ob-1',
          },
          createdAt: DateTime(2026, 10),
        ),
      );
      expect(pending!.value, const TextAnswer('merhaba'));
      expect(pending.status, OutboxStatus.queued);
    });

    test('the code the server used to raise reads as an unknown failure', () {
      final item = OutboxItem.fromJson(const {
        'id': 'ob-2',
        'rpc': submitAnswerRpc,
        'params': {
          'p_item': 'i1',
          'p_value': {'text': 'x'},
        },
        'createdAt': '2026-10-01T08:00:00Z',
        'status': 'failed',
        'attempts': 1,
        'failure': 'prediction_required',
      });
      expect(item.failure, isA<UnknownFailure>());
      expect(BackendCode.find('prediction_required'), isNull);
    });

    test('item_outcome reads without any of the guessing fields', () {
      final o = ItemOutcome.fromJson(const {'same': false});
      expect(o.same, isFalse);
      expect(o.followUp, isNull);
    });
  });
}
