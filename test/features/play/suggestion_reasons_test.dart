// ignore_for_file: prefer_const_literals_to_create_immutables
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/domain/suggestion_reasons.dart';
import 'package:atcha/features/play/domain/topic_bond.dart';
import 'package:flutter_test/flutter_test.dart';

ThemePack _pack(String id, {int questions = 146}) => ThemePack.fromJson({
  'id': id,
  'title': {'tr': id},
  'description': {'tr': id},
  'tone': 'light',
  'is_premium': false,
  'locked': false,
  'question_count': questions,
  'guide_count': 0,
  'games': [
    {
      'id': 'predict',
      'title': {'tr': 'predict'},
      'mode': 'match',
      'round_size': 5,
      'question_count': 10,
      'full_round': true,
    },
  ],
});

BondSuggestion _suggestion(String id, int together, {int questions = 146}) {
  final pack = _pack(id, questions: questions);
  return BondSuggestion(
    pack: pack,
    game: pack.games.single,
    bond: TopicBond(together: together, total: questions),
  );
}

List<SuggestionSignal> _signals(List<SuggestionReason> r) => [
  for (final x in r) x.signal,
];

void main() {
  group('"Neden bu?" only says what the suggestion rests on', () {
    test(
      'a topic you have not looked at together: fresh, and the day moves',
      () {
        final r = explainSuggestion(_suggestion('aile', 0));
        expect(_signals(r), [SuggestionSignal.fresh, SuggestionSignal.variety]);
      },
    );

    test('begun, close to the next stage: names the stage and the count', () {
      // 146 questions: the next stage begins at 16; 12 together = 4 to go.
      final r = explainSuggestion(_suggestion('derin', 12));
      expect(r.first.signal, SuggestionSignal.nearNext);
      expect(r.first.remaining, 4);
      expect(r.first.stage, BondStage.trust);
    });

    test('begun, far from the next stage: the stage they are at', () {
      final r = explainSuggestion(_suggestion('derin', 20));
      expect(r.first.signal, SuggestionSignal.started);
      expect(r.first.stage, BondStage.trust);
    });

    test('at the deepest stage it says so', () {
      final r = explainSuggestion(_suggestion('derin', 90));
      expect(r.first.signal, SuggestionSignal.deepest);
    });

    test('the topic just played is named when this one is its kin', () {
      final played = _pack('romantik');
      final r = explainSuggestion(_suggestion('yakinlik', 0), after: played);
      expect(r.first.signal, SuggestionSignal.kin);
      expect(r.first.topic?.id, 'romantik');
      // Not kin: no such line.
      final other = explainSuggestion(
        _suggestion('para', 0),
        after: _pack('romantik'),
      );
      expect(_signals(other), isNot(contains(SuggestionSignal.kin)));
    });

    test('never more than three short reasons', () {
      for (final together in [0, 3, 12, 20, 40, 90]) {
        final r = explainSuggestion(
          _suggestion('derin', together),
          after: _pack('iletisim'),
        );
        expect(r.length, lessThanOrEqualTo(3), reason: '$together');
      }
    });

    test('it matches what suggestBond weighs: the same near-stage window', () {
      // suggestBond adds weight when 6 or fewer questions remain; the
      // explanation calls that "close", no more and no less.
      const close = TopicBond(together: 10, total: 146);
      const far = TopicBond(together: 9, total: 146);
      expect(close.remaining, 6);
      expect(far.remaining, 7);
      expect(close.remaining <= suggestionNearStage, isTrue);
      expect(far.remaining <= suggestionNearStage, isFalse);
    });
  });
}
