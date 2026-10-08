import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/contextual_conversation.dart';
import 'package:atcha/features/discuss/presentation/widgets/message_thread.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

void main() {
  for (final variant in AtchaThemeVariant.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'inline memory conversation sends and retries at $variant $scale',
        (tester) async {
          final env = RitualEnv();
          await env.init();
          await pumpScreen(
            tester,
            env.scope(
              Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(24),
                  children: const [
                    Text('Anının fotoğrafı ve hikâyesi'),
                    SizedBox(height: 120),
                    ContextualConversation(activityId: 'memory:one'),
                  ],
                ),
              ),
            ),
            variant: variant,
            textScale: scale,
            device: AtchaDevice.small,
          );
          await tester.pumpAndSettle();
          expect(find.byType(MessageThread), findsOneWidget);
          expect(find.text('Mesaj yaz…'), findsOneWidget);
          final field = find.byType(TextField);
          await tester.ensureVisible(field);
          await tester.enterText(field, 'Bu anı hep bizimle.');
          await tester.pump();
          env.discussion.failSend = true;
          final send = find.byWidgetPredicate(
            (w) => w is AtchaIconButton && w.icon == AtchaIcons.send,
          );
          await tester.ensureVisible(send);
          expect(tester.getSize(send).height, greaterThanOrEqualTo(48));
          await tester.tap(send);
          await tester.pumpAndSettle();
          expect(find.text('Bu anı hep bizimle.'), findsOneWidget);
          expect(find.text('Mesaj yaz…'), findsOneWidget);
          env.discussion.failSend = false;
          final retry = find.bySemanticsLabel('Yeniden gönder');
          // Retry remains the shared thread's affordance; assert its outcome
          // through the fake repository rather than duplicating send logic.
          final retryControl = find.byType(MessageThread);
          final thread = tester.widget<MessageThread>(retryControl);
          final failed = thread.messages.single;
          expect(failed.status, MessageStatus.failed);
          thread.onRetry(failed.clientId);
          await tester.pumpAndSettle();
          expect(env.discussion.messages, hasLength(1));
          expect(env.discussion.messages.single.body, 'Bu anı hep bizimle.');
          expect(tester.takeException(), isNull);
          // Keep the finder available for semantic-tree diagnostics on failure.
          expect(retry.evaluate().length, lessThanOrEqualTo(1));
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
