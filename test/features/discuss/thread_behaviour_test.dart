import 'dart:async';

import 'package:atcha/features/discuss/data/typing_channel.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/discuss/presentation/thread_live.dart';
import 'package:atcha/features/discuss/presentation/widgets/contextual_conversation.dart';
import 'package:atcha/features/discuss/presentation/widgets/message_thread.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

/// "Yazıyor…" in both directions, in memory.
class _FakeTyping implements TypingChannel {
  final controller = StreamController<bool>.broadcast();
  final pings = <String>[];

  @override
  Stream<bool> partnerTyping(String conversation) => controller.stream;

  @override
  void ping(String conversation) => pings.add(conversation);
}

DiscussionMessage _msg(int i, {required int total, bool? mine}) =>
    DiscussionMessage(
      id: 'x-$i',
      activityId: 'a1',
      userId: (mine ?? i.isEven) ? 'user-me' : 'u-hilal',
      body: 'Mesaj numara $i',
      clientId: 'x-$i',
      createdAt: DateTime.now().subtract(Duration(minutes: total - i + 5)),
      mine: mine ?? i.isEven,
    );

bool _onScreen(WidgetTester t, String text) {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return false;
  final top = t.getTopLeft(finder.first).dy;
  final bottom = t.getBottomLeft(finder.first).dy;
  final height = t.view.physicalSize.height / t.view.devicePixelRatio;
  return top >= 0 && bottom <= height;
}

bool _composerFocused(WidgetTester t) =>
    t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

void main() {
  group('opening a conversation lands on the current context', () {
    Future<RitualEnv> open(
      WidgetTester t, {
      required int count,
      int unread = 0,
      bool focus = false,
      double textScale = 1,
      AtchaDevice device = AtchaDevice.standard,
    }) async {
      final env = RitualEnv();
      await env.init();
      env.discussion.unread = unread;
      env.discussion.messages.addAll([
        for (var i = 0; i < count; i++) _msg(i, total: count),
      ]);
      await pumpScreen(
        t,
        env.scope(DiscussionScreen(activityId: 'a1', focusComposer: focus)),
        textScale: textScale,
        device: device,
      );
      await t.pumpAndSettle();
      return env;
    }

    testWidgets(
      'asked to focus, a long thread still opens on its newest message and '
      'raises no keyboard by itself',
      (t) async {
        await open(t, count: 60, focus: true);
        expect(_onScreen(t, 'Mesaj numara 59'), isTrue);
        expect(_onScreen(t, 'Mesaj numara 0'), isFalse);
        expect(_composerFocused(t), isFalse);
        // The composer is on the page, ready.
        expect(find.byType(MessageComposer), findsOneWidget);
      },
    );

    testWidgets('a conversation not begun opens ready to be begun', (t) async {
      await open(t, count: 0, focus: true);
      expect(_composerFocused(t), isTrue);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('a conversation not begun does not take the keyboard unasked', (
      t,
    ) async {
      await open(t, count: 0);
      expect(_composerFocused(t), isFalse);
    });

    testWidgets('unread opens at the line, however long the thread', (t) async {
      await open(t, count: 90, unread: 4, focus: true);
      expect(_onScreen(t, 'Yeni mesajlar'), isTrue);
      expect(_onScreen(t, 'Mesaj numara 0'), isFalse);
      expect(_composerFocused(t), isFalse);
    });

    testWidgets('compact phone, large text: the newest message is in reach', (
      t,
    ) async {
      await open(t, count: 40, textScale: 2, device: AtchaDevice.small);
      expect(_onScreen(t, 'Mesaj numara 39'), isTrue);
      expect(t.takeException(), isNull);
    });

    testWidgets('opening it marks the thread read', (t) async {
      final env = await open(t, count: 5, unread: 2);
      expect(env.discussion.reads, contains('a1'));
    });

    testWidgets('your own message is followed down to', (t) async {
      final env = await open(t, count: 45);
      await t.enterText(find.byType(TextField), 'Geldim');
      await t.pump();
      await t.tap(find.bySemanticsLabel('Gönder'));
      await t.pumpAndSettle();
      expect(env.discussion.messages.last.body, 'Geldim');
      expect(_onScreen(t, 'Geldim'), isTrue);
    });
  });

  group('both surfaces keep the same rhythm', () {
    testWidgets('the thread screen re-reads on the shared interval', (t) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(t, env.scope(const DiscussionScreen(activityId: 'a1')));
      await t.pumpAndSettle();
      final before = env.discussion.gets;
      await t.pump(discussionPollInterval + const Duration(seconds: 1));
      expect(env.discussion.gets, greaterThan(before));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('and so does the conversation under a result', (t) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          const Scaffold(
            body: SingleChildScrollView(
              child: ContextualConversation(activityId: 'a1'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final before = env.discussion.gets;
      await t.pump(discussionPollInterval + const Duration(seconds: 1));
      expect(env.discussion.gets, greaterThan(before));
      await t.pumpWidget(const SizedBox());
    });

    for (final screen in [true, false]) {
      testWidgets(
        'typing, both ways, on the ${screen ? 'thread screen' : 'result'}',
        (t) async {
          final typing = _FakeTyping();
          addTearDown(typing.controller.close);
          final env = RitualEnv(
            extra: [typingChannelProvider.overrideWithValue(typing)],
          );
          await env.init();
          await pumpScreen(
            t,
            env.scope(
              screen
                  ? const DiscussionScreen(activityId: 'a1')
                  : const Scaffold(
                      body: SingleChildScrollView(
                        child: ContextualConversation(activityId: 'a1'),
                      ),
                    ),
            ),
          );
          await t.pumpAndSettle();
          expect(find.byKey(const ValueKey('typing-bubble')), findsNothing);
          // Your partner is writing: three soft dots on their side.
          typing.controller.add(true);
          await t.pump();
          await t.pump(const Duration(milliseconds: 300));
          expect(find.byKey(const ValueKey('typing-bubble')), findsOneWidget);
          typing.controller.add(false);
          await t.pump();
          await t.pump(const Duration(milliseconds: 300));
          expect(find.byKey(const ValueKey('typing-bubble')), findsNothing);
          // You are writing: one signal, not one per letter.
          await t.enterText(find.byType(TextField), 'Gel');
          await t.enterText(find.byType(TextField), 'Gelsene');
          await t.pump();
          expect(typing.pings, ['a1']);
          await t.pumpWidget(const SizedBox());
        },
      );
    }
  });

  group('a message you send arrives from the composer', () {
    testWidgets('it rises into place once and then rests', (t) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          const Scaffold(
            body: SingleChildScrollView(
              child: ContextualConversation(activityId: 'a1'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Selam');
      await t.pump();
      await t.tap(find.bySemanticsLabel('Gönder'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 20));
      final rising = t.getTopLeft(find.text('Selam')).dy;
      await t.pumpAndSettle();
      final resting = t.getTopLeft(find.text('Selam')).dy;
      expect(rising, greaterThan(resting), reason: 'it slid up into place');
      // Nothing keeps moving once it has landed.
      await t.pump(const Duration(milliseconds: 500));
      expect(t.getTopLeft(find.text('Selam')).dy, resting);
    });

    testWidgets('with reduced motion it is simply there', (t) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          const Scaffold(
            body: SingleChildScrollView(
              child: ContextualConversation(activityId: 'a1'),
            ),
          ),
        ),
        reduceMotion: true,
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Selam');
      await t.pump();
      await t.tap(find.bySemanticsLabel('Gönder'));
      await t.pump();
      final first = t.getTopLeft(find.text('Selam')).dy;
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('Selam')).dy, first);
    });
  });
}
