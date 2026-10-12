import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a memory thread with the partner’s comment parses (no activity id)',
    () {
      final d = DiscussionDetail.fromJson({
        'id': '341d65a1-f59e-449f-9dfe-9d2cfb1dccca',
        'kind': 'custom',
        'category': 'question',
        'day': '2026-09-26',
        'title': const {'tr': 'Anı'},
        'can_discuss': true,
        'items': const <Object?>[],
        'reactions': const <Object?>[],
        'total': 0,
        'my_answered': 0,
        'partner_answered': 0,
        'revealed': 0,
        'message_count': 2,
        'messages': [
          for (final (mine, user) in [(false, 'p'), (true, 'm')])
            {
              'id': 'msg-$user',
              'activity_id': null,
              'memory_id': '341d65a1-f59e-449f-9dfe-9d2cfb1dccca',
              'user_id': user,
              'body': 'Yorum $user',
              'client_id': 'c-$user',
              'created_at': '2026-10-12T09:37:02Z',
              'mine': mine,
              'photo': null,
              'reply_to': null,
              'reactions': <Object?>[],
            },
        ],
      });
      expect(d.messages, hasLength(2));
      expect(d.messages.first.mine, isFalse);
      expect(d.messages.last.mine, isTrue);
      expect(
        d.messages.first.activityId,
        'memory:341d65a1-f59e-449f-9dfe-9d2cfb1dccca',
      );
    },
  );
}
