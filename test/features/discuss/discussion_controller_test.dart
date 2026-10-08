import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discussion_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';

void main() {
  test(
    'paging and refresh keep all 85 messages sharing one timestamp',
    () async {
      final env = RitualEnv();
      await env.init();
      final at = DateTime.utc(2026, 10, 8);
      env.discussion.messages.addAll([
        for (var i = 0; i < 85; i++)
          DiscussionMessage(
            id: i.toString().padLeft(3, '0'),
            clientId: 'client-$i',
            activityId: 'thread',
            userId: 'user-me',
            body: 'Message $i',
            createdAt: at,
            mine: true,
          ),
      ]);
      final c = ProviderContainer.test(overrides: env.overrides);
      c.listen(discussionProvider('thread'), (_, _) {});
      await c.read(discussionProvider('thread').future);
      final controller = c.read(discussionProvider('thread').notifier);
      expect(
        c.read(discussionProvider('thread')).value!.messages,
        hasLength(40),
      );
      await controller.loadOlder();
      await controller.loadOlder();
      await controller.refresh();
      final messages = c.read(discussionProvider('thread')).value!.messages;
      expect(messages, hasLength(85));
      expect(messages.map((m) => m.id).toSet(), hasLength(85));
      expect(messages.first.id, '000');
      expect(messages.last.id, '084');
      expect(controller.hasOlder, false);
    },
  );
  test(
    'failed memory comment retries idempotently and refresh keeps it visible',
    () async {
      final env = RitualEnv();
      await env.init();
      final c = ProviderContainer.test(overrides: env.overrides);
      const id = 'memory:example';
      c.listen(discussionProvider(id), (_, _) {});
      await c.read(discussionProvider(id).future);
      final controller = c.read(discussionProvider(id).notifier);
      env.discussion.failSend = true;
      await controller.send('Hello');
      final failed = c.read(discussionProvider(id)).value!.messages.single;
      expect(failed.status, MessageStatus.failed);
      await controller.refresh();
      expect(
        c.read(discussionProvider(id)).value!.messages.single.clientId,
        failed.clientId,
      );
      env.discussion.failSend = false;
      await controller.retry(failed.clientId);
      expect(
        c.read(discussionProvider(id)).value!.messages.single.status,
        MessageStatus.sent,
      );
      expect(c.read(discussionProvider(id)).value!.summary.messageCount, 1);
      await controller.retry(failed.clientId);
      await controller.refresh();
      expect(env.discussion.messages, hasLength(1));
      expect(c.read(discussionProvider(id)).value!.messages, hasLength(1));
    },
  );
  test('failed reaction reverts only the optimistic change', () async {
    final env = RitualEnv();
    await env.init();
    final c = ProviderContainer.test(overrides: env.overrides);
    const id = 'activity';
    c.listen(discussionProvider(id), (_, _) {});
    await c.read(discussionProvider(id).future);
    final controller = c.read(discussionProvider(id).notifier);
    await controller.toggleReaction('❤️', on: true);
    env.discussion.failReaction = true;
    await expectLater(
      controller.toggleReaction('✨', on: true),
      throwsA(anything),
    );
    expect(
      c
          .read(discussionProvider(id))
          .value!
          .summary
          .reactions
          .map((r) => r.emoji),
      ['❤️'],
    );
  });
}
