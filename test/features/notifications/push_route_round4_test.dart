import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:flutter_test/flutter_test.dart';

const _item = '40a21acc-58c7-4e1c-85b0-b1fa553bd70b';

void main() {
  test('a custom question push opens the question', () {
    for (final kind in ['question_asked', 'question_answered']) {
      expect(pushRoute(PushTap(kind: kind, refId: _item)), '/answer/$_item');
      expect(pushRoute(PushTap(kind: kind, refId: 'not-a-uuid')), '/today');
    }
  });

  test('guide pushes open the exact guide session', () {
    for (final kind in ['guide_started', 'guide_turn', 'guide_results']) {
      expect(
        pushRoute(PushTap(kind: kind, refId: _item)),
        '/guides/session/$_item',
      );
    }
  });
}
