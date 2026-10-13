import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/contextual_conversation.dart';
import 'package:atcha/features/discuss/presentation/widgets/message_thread.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

void main() {
  test('a reply carries the quoted message from the server JSON', () {
    final m = DiscussionMessage.fromJson({
      'id': 'm2',
      'activity_id': 'a1',
      'user_id': 'me',
      'body': 'Bence de!',
      'client_id': 'c2',
      'created_at': '2026-10-13T10:00:00Z',
      'mine': true,
      'reply_to': {
        'id': 'm1',
        'user_id': 'partner',
        'body': 'Bu akşam deniz kenarı?',
        'has_photo': false,
      },
    });
    expect(m.replyTo?.id, 'm1');
    expect(m.replyTo?.body, 'Bu akşam deniz kenarı?');
    expect(m.withStatus(MessageStatus.failed).replyTo?.id, 'm1');
    final plain = DiscussionMessage.fromJson({
      'id': 'm3',
      'activity_id': 'a1',
      'user_id': 'me',
      'body': 'x',
      'client_id': 'c3',
      'created_at': '2026-10-13T10:00:00Z',
    });
    expect(plain.replyTo, isNull, reason: 'older messages have no quote');
  });

  testWidgets('press and hold a message, answer it, the reply quotes it', (
    tester,
  ) async {
    final env = RitualEnv();
    await env.init();
    env.discussion.messages.add(
      DiscussionMessage(
        id: 'p-1',
        activityId: 'memory:one',
        userId: 'user-partner',
        body: 'Bu akşam deniz kenarı?',
        clientId: 'p-1',
        createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
        mine: false,
      ),
    );
    await pumpScreen(
      tester,
      env.scope(
        Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: const [ContextualConversation(activityId: 'memory:one')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Bir mesajı yanıtlamak için üzerine basılı tut.'),
      findsOneWidget,
    );
    await tester.longPress(find.text('Bu akşam deniz kenarı?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yanıtlıyorsun · '), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Olur, gün batımında.');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Gönder'));
    await tester.pumpAndSettle();
    final sent = env.discussion.messages.last;
    expect(sent.body, 'Olur, gün batımında.');
    expect(sent.replyTo?.id, 'p-1', reason: 'sent with p_reply_to');
    // The bar is gone and the bubble shows the quote above the reply.
    expect(find.textContaining('Yanıtlıyorsun · '), findsNothing);
    expect(find.text('Bu akşam deniz kenarı?'), findsNWidgets(2));
    final thread = tester.widget<MessageThread>(find.byType(MessageThread));
    expect(thread.onReply, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
