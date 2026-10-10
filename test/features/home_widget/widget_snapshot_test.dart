import 'dart:convert';

import 'package:atcha/features/home_widget/widget_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('privacy false removes the name from persisted native data', () {
    const snapshot = AtchaWidgetSnapshot(
      partnerName: 'Hilal',
      showNames: false,
      kind: 'discussion_message',
      targetType: 'thread',
      targetId: 'a0000000-0000-4000-8000-000000000001',
    );
    final json = snapshot.toJson();
    expect(json['partner_name'], '');
    expect(jsonEncode(json), isNot(contains('Hilal')));
    expect(json.keys, isNot(contains('body')));
    expect(
      widgetRoute(snapshot.link),
      '/discussion/a0000000-0000-4000-8000-000000000001',
    );
  });
  test(
    'only whitelisted metadata survives a round trip; forged paths never route',
    () {
      final s = AtchaWidgetSnapshot.fromJson({
        'body': 'PRIVATE MESSAGE',
        'answer': 'PRIVATE ANSWER',
        'route': '/admin',
        'partner_name': 'Hilal',
        'states': ['both', 'fake', 'mine'],
        'kind': 'discussion_message',
        'target_type': 'thread',
        'target_id': '/admin',
      });
      expect(jsonEncode(s.toJson()), isNot(contains('PRIVATE')));
      expect(s.states, ['both', 'open', 'mine']);
      expect(widgetRoute(s.link), '/discuss');
      expect(widgetRoute(Uri.parse('https://other.example/widget')), isNull);
      expect(AtchaWidgetSnapshot.todayStates(null), ['open', 'open', 'open']);
    },
  );
}
