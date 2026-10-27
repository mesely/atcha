import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/contextual_conversation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

void main() {
  test('a reply carries the quoted message from the server JSON', () {
    final m = DiscussionMessage.fromJson(const {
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
    final plain = DiscussionMessage.fromJson(const {
      'id': 'm3',
      'activity_id': 'a1',
      'user_id': 'me',
      'body': 'x',
      'client_id': 'c3',
      'created_at': '2026-10-13T10:00:00Z',
    });
    expect(plain.replyTo, isNull, reason: 'older messages have no quote');
  });

  DiscussionMessage msg(String id, String body, {required bool mine}) =>
      DiscussionMessage(
        id: id,
        activityId: 'memory:one',
        userId: mine ? 'u-selman' : 'u-hilal',
        body: body,
        clientId: id,
        createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
        mine: mine,
      );

  Future<RitualEnv> open(
    WidgetTester tester,
    List<DiscussionMessage> messages,
  ) async {
    final env = RitualEnv();
    await env.init();
    env.discussion.messages.addAll(messages);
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
    return env;
  }

  testWidgets('swipe a message right to answer it; the reply quotes it', (
    tester,
  ) async {
    final env = await open(tester, [
      msg('p-1', 'Bu akşam deniz kenarı?', mine: false),
    ]);
    expect(
      find.text(
        'Bir mesajı sağa çekerek yanıtlayabilir, basılı tutarak daha '
        'fazlasını görebilirsiniz.',
      ),
      findsOneWidget,
    );
    // A short pull springs back and does nothing.
    await tester.drag(find.text('Bu akşam deniz kenarı?'), const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yanıtlıyorsun · '), findsNothing);
    // Past the threshold: reply.
    await tester.drag(find.text('Bu akşam deniz kenarı?'), const Offset(90, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yanıtlıyorsun · '), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Olur, gün batımında.');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Gönder'));
    await tester.pumpAndSettle();
    final sent = env.discussion.messages.last;
    expect(sent.body, 'Olur, gün batımında.');
    expect(sent.replyTo?.id, 'p-1', reason: 'sent with p_reply_to');
    expect(find.textContaining('Yanıtlıyorsun · '), findsNothing);
    expect(find.text('Bu akşam deniz kenarı?'), findsNWidgets(2));
    // The message stayed: a swipe never removes anything.
    expect(env.discussion.deletes, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets("a partner's message: Reply and Copy, never Edit or Delete", (
    tester,
  ) async {
    await open(tester, [msg('p-1', 'Bu akşam deniz kenarı?', mine: false)]);
    await tester.longPress(find.text('Bu akşam deniz kenarı?'));
    await tester.pumpAndSettle();
    expect(find.text('Yanıtla'), findsOneWidget);
    expect(find.text('Kopyala'), findsOneWidget);
    expect(find.text('Düzenle'), findsNothing);
    expect(find.text('Sil'), findsNothing);
  });

  testWidgets('your own message: Copy, Edit and Delete; copy puts the text '
      'on the clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester, [msg('m-1', 'Yarın erken çıkalım', mine: true)]);
    await tester.longPress(find.text('Yarın erken çıkalım'));
    await tester.pumpAndSettle();
    expect(find.text('Kopyala'), findsOneWidget);
    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Sil'), findsOneWidget);
    expect(find.text('Yanıtla'), findsNothing);
    await tester.tap(find.text('Kopyala'));
    await tester.pumpAndSettle();
    expect(copied, 'Yarın erken çıkalım');
  });

  testWidgets('edit your own message: the text changes and says so', (
    tester,
  ) async {
    final env = await open(tester, [
      msg('m-1', 'Yarın erken çıkalım', mine: true),
    ]);
    await tester.longPress(find.text('Yarın erken çıkalım'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Düzenle'));
    await tester.pumpAndSettle();
    expect(find.text('Mesajını düzenliyorsun'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Yarın erken çıkalım',
    );
    await tester.enterText(find.byType(TextField), 'Yarın 8’de çıkalım');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Gönder'));
    await tester.pumpAndSettle();
    expect(env.discussion.edits, [('m-1', 'Yarın 8’de çıkalım')]);
    expect(find.text('Yarın 8’de çıkalım'), findsOneWidget);
    expect(find.textContaining('düzenlendi'), findsOneWidget);
    expect(find.text('Mesajını düzenliyorsun'), findsNothing);
    // An edit is not a new message.
    expect(env.discussion.messages, hasLength(1));
  });

  testWidgets('delete your own message after confirming', (tester) async {
    final env = await open(tester, [msg('m-1', 'Yanlış mesaj', mine: true)]);
    await tester.longPress(find.text('Yanlış mesaj'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Bu mesaj silinsin mi?'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(env.discussion.deletes, isEmpty);
    expect(find.text('Yanlış mesaj'), findsOneWidget);
    await tester.longPress(find.text('Yanlış mesaj'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AtchaButton, 'Sil').last);
    await tester.pumpAndSettle();
    expect(env.discussion.deletes, ['m-1']);
    expect(find.text('Yanlış mesaj'), findsNothing);
  });
}
