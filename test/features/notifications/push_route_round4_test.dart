import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:flutter_test/flutter_test.dart';

const _item = '40a21acc-58c7-4e1c-85b0-b1fa553bd70b';

void main() {
  test('a custom question push opens the question', () {
    for (final kind in [
      'question_asked',
      'question_answered',
      'question_nudge',
    ]) {
      expect(pushRoute(PushTap(kind: kind, refId: _item)), '/answer/$_item');
      expect(pushRoute(PushTap(kind: kind, refId: 'not-a-uuid')), '/today');
    }
  });

  test('guide pushes open the exact guide session', () {
    for (final kind in [
      'guide_started',
      'guide_turn',
      'guide_results',
      'guide_nudge',
    ]) {
      expect(
        pushRoute(PushTap(kind: kind, refId: _item)),
        '/guides/session/$_item',
      );
    }
  });
  test(
    'game nudge opens the exact session and malformed ids fall back safely',
    () {
      expect(
        pushRoute(const PushTap(kind: 'game_nudge', refId: _item)),
        '/play/session/$_item',
      );
      expect(
        pushRoute(const PushTap(kind: 'game_nudge', refId: 'broken')),
        '/play',
      );
    },
  );
}
