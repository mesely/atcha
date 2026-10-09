import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _item({
  Object? presentation = 'check_in',
  Object? followUp,
}) => {
  'id': 'i1',
  'activity_id': 'a1',
  'format': 'scale',
  'mode': 'match',
  'allow_prediction': false,
  'prompt': {
    'tr': 'Bugün kendini nasıl hissediyorsun?',
    'en': 'How are you feeling today?',
  },
  'options': null,
  'scale_labels': {
    'min': {'tr': 'Biraz yorgun ve dağınık', 'en': 'A bit tired and scattered'},
    'max': {'tr': 'Hafif ve keyifli', 'en': 'Light and happy'},
  },
  'tone': 'light',
  'pack_id': 'gunluk',
  'presentation': presentation,
  'follow_up': followUp,
  'my_answered': true,
  'partner_answered': true,
  'revealed': true,
};

void main() {
  group('daily presentation kind', () {
    test('every wire value maps; unknown reads as a plain question; null stays null', () {
      for (final p in DailyPresentation.values) {
        expect(DailyPresentation.parse(p.wire), p);
      }
      expect(
        DailyPresentation.parse('would_you_rather'),
        DailyPresentation.wouldYouRather,
      );
      expect(
        DailyPresentation.parse('tiny_challenge'),
        DailyPresentation.tinyChallenge,
      );
      expect(DailyPresentation.parse('poem'), DailyPresentation.question);
      expect(DailyPresentation.parse(null), isNull);
    });

    test('ActivityItem carries it and keeps it through withStatus', () {
      final item = ActivityItem.fromJson(_item());
      expect(item.presentation, DailyPresentation.checkIn);
      expect(
        item.withStatus(ItemStatus.empty).presentation,
        DailyPresentation.checkIn,
      );
      expect(
        ActivityItem.fromJson(_item(presentation: null)).presentation,
        isNull,
      );
    });

    test('the catalog question id is read and kept through withStatus', () {
      final item = ActivityItem.fromJson({..._item(), 'question_id': 'd_042'});
      expect(item.questionId, 'd_042');
      expect(item.withStatus(ItemStatus.empty).questionId, 'd_042');
      expect(ActivityItem.fromJson(_item()).questionId, isNull);
    });

    test('Today exposes the follow-up only when the server sent one', () {
      Map<String, Object?> doc(Object? followUp) => TodayPayload.document(
        today: {
          'couple': {'id': 'c', 'day': '2026-10-05'},
          'item': _item(followUp: followUp),
          'open_count': 0,
        },
      );
      final with_ = TodayPayload.fromJson(
        doc({
          'tr': 'O çocuktan bugün ne kaldı?',
          'en': 'What is left of that kid?',
        }),
      );
      expect(with_.followUp!.resolve('tr'), 'O çocuktan bugün ne kaldı?');
      expect(with_.item!.presentation, DailyPresentation.checkIn);
      expect(TodayPayload.fromJson(doc(null)).followUp, isNull);
    });
  });

  test('activity kinds', () {
    expect(ActivityKind.parse('guide'), ActivityKind.guide);
    expect(ActivityKind.parse('custom'), ActivityKind.custom);
    expect(ActivityKind.parse('nope'), ActivityKind.daily);
  });

  test('the laugh reaction round-trips; old kinds are unchanged', () {
    expect(ReactionKind.parse('laugh'), ReactionKind.laugh);
    expect(ReactionKind.laugh.wire, 'laugh');
    expect(ReactionKind.parse('heart'), ReactionKind.heart);
    final r = ReactionRecord.fromJson(const {
      'item_id': 'i',
      'user_id': 'u',
      'kind': 'laugh',
      'note': null,
    });
    expect(r.kind, ReactionKind.laugh);
  });

  test('item_outcome follow-up', () {
    final o = ItemOutcome.fromJson(const {
      'same': true,
      'follow_up': {
        'tr': 'Bu üç şey zamanla değişti mi?',
        'en': 'Have these three things changed over time?',
      },
    });
    expect(
      o.followUp!.resolve('en'),
      'Have these three things changed over time?',
    );
    expect(o.withPartnerPrediction(PredictionResult.hit).followUp, o.followUp);
    expect(ItemOutcome.fromJson(const {'same': true}).followUp, isNull);
  });

  test('date ideas carry art and minutes', () {
    final idea = DateIdea.fromJson(const {
      'id': 'di_gece_yuruyusu',
      'title': {'tr': 'Gece yürüyüşü'},
      'body': {'tr': 'Akşam yemeğinden sonra kısa bir yürüyüş.'},
      'tags': ['disarida', 'ucretsiz', 'kisa', 'romantik', 'spontane'],
      'budget': 0,
      'art': 'moon',
      'minutes': 45,
    });
    expect(idea.art, 'moon');
    expect(idea.minutes, 45);
    expect(idea.tags, containsAll([IdeaTag.disarida, IdeaTag.spontane]));
    final old = DateIdea.fromJson(const {'id': 'x', 'title': {}, 'body': {}});
    expect(old.art, isNull);
    expect(old.minutes, isNull);
  });
}
