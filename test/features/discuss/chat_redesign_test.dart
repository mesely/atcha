import 'dart:math' as math;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/discuss/presentation/widgets/contextual_conversation.dart';
import 'package:atcha/features/discuss/presentation/widgets/message_thread.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

DiscussionMessage _msg(
  String id,
  String body, {
  required bool mine,
  int minutesAgo = 3,
  List<ReactionSummary> reactions = const [],
}) => DiscussionMessage(
  id: id,
  activityId: 'memory:one',
  userId: mine ? 'user-me' : 'u-hilal',
  body: body,
  clientId: id,
  createdAt: DateTime.now().subtract(Duration(minutes: minutesAgo)),
  mine: mine,
  reactions: reactions,
);

/// Whether the text is inside the visible area (the thread builds all of its
/// messages, so presence in the tree says nothing).
bool _onScreen(WidgetTester t, String text) {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return false;
  final top = t.getTopLeft(finder.first).dy;
  final bottom = t.getBottomLeft(finder.first).dy;
  final height = t.view.physicalSize.height / t.view.devicePixelRatio;
  return top >= 0 && bottom <= height;
}

void main() {
  group('message reactions parse', () {
    test('a message carries its reactions, with who put them there', () {
      final m = DiscussionMessage.fromJson(const {
        'id': 'm1',
        'activity_id': 'a1',
        'user_id': 'u1',
        'body': 'x',
        'client_id': 'c1',
        'created_at': '2026-10-13T10:00:00Z',
        'reactions': [
          {
            'emoji': '❤️',
            'count': 2,
            'mine': true,
            'user_ids': ['u1', 'u2'],
          },
        ],
      });
      expect(m.reactions.single.emoji, '❤️');
      expect(m.reactions.single.userIds, ['u1', 'u2']);
      expect(m.withReactions(const []).reactions, isEmpty);
    });
  });

  group('liking and reacting', () {
    Future<List<String>> pumpThread(
      WidgetTester t,
      List<ReactionSummary> reactions,
    ) async {
      final sent = <String>[];
      await pumpScreen(
        t,
        Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              MessageThread(
                messages: [
                  _msg('p-1', 'Merhaba', mine: false, reactions: reactions),
                ],
                myName: 'Selman',
                partnerName: 'Hilal',
                myUserId: 'user-me',
                onRetry: (_) {},
                onReact: (_, e) => sent.add(e),
              ),
            ],
          ),
        ),
      );
      await t.pump();
      return sent;
    }

    testWidgets('a double tap puts a heart on the message, once', (t) async {
      final sent = await pumpThread(t, const []);
      await t.tap(find.text('Merhaba'));
      await t.pump(const Duration(milliseconds: 40));
      await t.tap(find.text('Merhaba'));
      await t.pumpAndSettle();
      expect(sent, ['❤️']);
    });

    testWidgets('a double tap never takes your heart back', (t) async {
      final sent = await pumpThread(t, const [
        ReactionSummary(
          emoji: '❤️',
          count: 1,
          mine: true,
          userIds: ['user-me'],
        ),
      ]);
      await t.tap(find.text('Merhaba'));
      await t.pump(const Duration(milliseconds: 40));
      await t.tap(find.text('Merhaba'));
      await t.pumpAndSettle();
      expect(sent, isEmpty);
    });

    testWidgets('the menu offers the spicy ones, and + opens every emoji', (
      t,
    ) async {
      final sent = await pumpThread(t, const []);
      await t.longPress(find.text('Merhaba'));
      await t.pumpAndSettle();
      for (final e in ['❤️', '🔥', '😏', '🥵']) {
        expect(find.bySemanticsLabel(e), findsWidgets, reason: e);
      }
      await t.tap(find.byKey(const ValueKey('reaction-more')));
      await t.pumpAndSettle();
      // The picker lists the spicy group among the others.
      expect(find.text('Ateşli'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('🍑').first);
      await t.pumpAndSettle();
      expect(sent, ['🍑']);
    });
  });

  group('how reactions are shown', () {
    Future<void> show(
      WidgetTester t,
      List<ReactionSummary> r, {
      bool mine = false,
    }) async {
      await pumpScreen(
        t,
        Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              MessageThread(
                messages: [_msg('p-1', 'Merhaba', mine: mine, reactions: r)],
                myName: 'Selman',
                partnerName: 'Hilal',
                myUserId: 'user-me',
                onRetry: (_) {},
                onReact: (_, _) {},
              ),
            ],
          ),
        ),
      );
      // The pop settles before anything is measured.
      await t.pumpAndSettle();
    }

    ReactionSummary one(String emoji, {bool mine = false}) => ReactionSummary(
      emoji: emoji,
      count: 1,
      mine: mine,
      userIds: [mine ? 'user-me' : 'u-hilal'],
    );

    /// How big an emoji is drawn (the chip's glyph is half its height).
    double glyph(WidgetTester t, String emoji) =>
        t.widget<Text>(find.text(emoji)).style!.fontSize!;

    Rect bubble(WidgetTester t) => t.getRect(
      find
          .ancestor(of: find.text('Merhaba'), matching: find.byType(Container))
          .first,
    );

    testWidgets('one reaction is one emoji, drawn larger', (t) async {
      await show(t, [one('🥹')]);
      expect(find.text('🥹'), findsOneWidget);
      final single = glyph(t, '🥹');
      await show(t, [one('😂'), one('🔥', mine: true)]);
      // Two grouped are each a little smaller than a lone one.
      expect(glyph(t, '😂'), lessThan(single));
      expect(glyph(t, '🔥'), lessThan(single));
    });

    testWidgets('the heart is the board\'s own line heart, not an emoji', (
      t,
    ) async {
      await show(t, [one('❤️')]);
      expect(find.text('❤️'), findsNothing);
      expect(find.byType(AtIcon), findsOneWidget);
    });

    testWidgets('two and three sit grouped, close, one emoji each', (t) async {
      await show(t, [one('😂'), one('🔥', mine: true)]);
      expect(find.text('😂'), findsOneWidget);
      expect(find.text('🔥'), findsOneWidget);
      var gap =
          (t.getCenter(find.text('🔥')).dx - t.getCenter(find.text('😂')).dx)
              .abs();
      final size = glyph(t, '😂') * 2;
      expect(gap, lessThan(size * 1.6), reason: 'together, not spread out');
      expect(gap, greaterThan(size), reason: 'both stay readable');

      await show(t, [one('😂'), one('🔥', mine: true), one('🥹', mine: true)]);
      expect(find.text('😂'), findsOneWidget);
      expect(find.text('🔥'), findsOneWidget);
      expect(find.text('🥹'), findsOneWidget);
      gap = (t.getCenter(find.text('🥹')).dx - t.getCenter(find.text('🔥')).dx)
          .abs();
      expect(gap, lessThan(size * 1.6));
    });

    testWidgets('two people on one emoji are two emoji, never "🔥 2"', (
      t,
    ) async {
      await show(t, const [
        ReactionSummary(
          emoji: '🔥',
          count: 2,
          mine: true,
          userIds: ['user-me', 'u-hilal'],
        ),
      ]);
      expect(find.text('🔥'), findsNWidgets(2));
      expect(find.text('🔥 2'), findsNothing);
    });

    testWidgets('more than three fold into counts and do not overflow', (
      t,
    ) async {
      await show(t, const [
        ReactionSummary(
          emoji: '❤️',
          count: 2,
          mine: true,
          userIds: ['user-me', 'u-hilal'],
        ),
        ReactionSummary(
          emoji: '😂',
          count: 1,
          mine: false,
          userIds: ['u-hilal'],
        ),
        ReactionSummary(
          emoji: '🔥',
          count: 1,
          mine: true,
          userIds: ['user-me'],
        ),
      ]);
      expect(find.text('❤️ 2'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    for (final mine in [false, true]) {
      testWidgets(
        'a reaction never widens or covers the ${mine ? 'own' : 'partner'} '
        'bubble',
        (t) async {
          await show(t, const [], mine: mine);
          final plain = bubble(t);
          await show(t, [one('❤️'), one('😂', mine: true)], mine: mine);
          final reacted = bubble(t);
          expect(reacted.width, plain.width, reason: 'same width');
          expect(reacted.height, plain.height, reason: 'same bubble');
          // The reactions sit under it, never over its words.
          final top = t.getRect(find.text('😂')).top;
          expect(top, greaterThanOrEqualTo(reacted.bottom));
        },
      );
    }
  });

  group('the two bubbles stay apart in both themes', () {
    double contrast(Color a, Color b) {
      double lum(Color c) {
        double ch(double v) => v <= 0.03928
            ? v / 12.92
            : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
        return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
      }

      final l1 = lum(a);
      final l2 = lum(b);
      return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
    }

    for (final variant in AtchaThemeVariant.values) {
      testWidgets('${variant.name}: AA text and a clear difference', (t) async {
        late KonusBubbleTones tones;
        await pumpScreen(
          t,
          Builder(
            builder: (context) {
              tones = KonusBubbleTones.of(context.at);
              return const SizedBox();
            },
          ),
          variant: variant,
        );
        expect(
          contrast(tones.onMine, tones.mine),
          greaterThanOrEqualTo(4.5),
          reason: 'your words',
        );
        expect(
          contrast(tones.onTheirs, tones.theirs),
          greaterThanOrEqualTo(4.5),
          reason: 'your partner\'s words',
        );
        // You and your partner are told apart by tone alone (not hue-coded
        // by gender): cream paper against a warm kraft.
        expect(contrast(tones.mine, tones.theirs), greaterThanOrEqualTo(1.2));
      });
    }
  });

  group('putting a reaction on a message', () {
    Future<RitualEnv> open(WidgetTester tester) async {
      final env = RitualEnv();
      await env.init();
      env.discussion.messages.addAll([
        _msg('p-1', 'Bu akşam deniz kenarı?', mine: false),
        _msg('m-1', 'Olur!', mine: true, minutesAgo: 2),
      ]);
      await pumpScreen(
        tester,
        env.scope(
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(24),
              children: const [
                ContextualConversation(activityId: 'memory:one'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets(
      'long press shows the strip; a tap puts it on, again takes it back',
      (t) async {
        final env = await open(t);
        await t.longPress(find.text('Bu akşam deniz kenarı?'));
        await t.pumpAndSettle();
        // The strip of quick emoji sits above the actions.
        expect(find.text('Yanıtla'), findsOneWidget);
        await t.tap(find.text('😂').last);
        await t.pumpAndSettle();
        expect(env.discussion.messageReactions['p-1']?.single.emoji, '😂');
        expect(find.text('😂'), findsOneWidget, reason: 'shown on the bubble');
        // The menu opens again with it lit; tapping it takes it back.
        await t.pump(const Duration(milliseconds: 400));
        await t.longPress(find.text('Bu akşam deniz kenarı?'));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('reaction-😂')));
        await t.pumpAndSettle();
        expect(env.discussion.messageReactions['p-1'], isEmpty);
        expect(t.takeException(), isNull);
      },
    );

    testWidgets('your own message can take a reaction too', (t) async {
      final env = await open(t);
      await t.longPress(find.text('Olur!'));
      await t.pumpAndSettle();
      expect(find.text('Düzenle'), findsOneWidget);
      await t.tap(find.text('❤️').last);
      await t.pumpAndSettle();
      expect(env.discussion.messageReactions['m-1']?.single.emoji, '❤️');
    });

    testWidgets('a failed reaction is put back', (t) async {
      final env = await open(t);
      env.discussion.failReaction = true;
      await t.longPress(find.text('Bu akşam deniz kenarı?'));
      await t.pumpAndSettle();
      await t.tap(find.text('🔥').last);
      await t.pumpAndSettle();
      expect(find.text('🔥'), findsNothing);
    });
  });

  group('where a thread opens', () {
    Future<RitualEnv> openThread(
      WidgetTester tester, {
      required int count,
      int unread = 0,
    }) async {
      final env = RitualEnv();
      await env.init();
      env.discussion.unread = unread;
      for (var i = 0; i < count; i++) {
        env.discussion.messages.add(
          _msg(
            'x-$i',
            'Mesaj numara $i',
            mine: i.isEven,
            minutesAgo: count - i + 5,
          ),
        );
      }
      await pumpScreen(
        tester,
        env.scope(const DiscussionScreen(activityId: 'a1')),
      );
      await tester.pumpAndSettle();
      return env;
    }

    testWidgets('a long thread opens on its newest message', (t) async {
      await openThread(t, count: 38);
      expect(_onScreen(t, 'Mesaj numara 37'), isTrue);
      expect(_onScreen(t, 'Mesaj numara 0'), isFalse);
    });

    testWidgets('unread messages open at the line above them', (t) async {
      await openThread(t, count: 38, unread: 3);
      expect(_onScreen(t, 'Yeni mesajlar'), isTrue);
      // The three newest of your partner's (odd indexes) are 33, 35, 37.
      expect(_onScreen(t, 'Mesaj numara 33'), isTrue);
      // The line sits above the newest messages (as far up as the end of
      // the thread lets it), with the unread ones below it.
      expect(
        t.getTopLeft(find.text('Yeni mesajlar')).dy,
        lessThan(t.getTopLeft(find.text('Mesaj numara 33')).dy),
      );
      expect(_onScreen(t, 'Mesaj numara 37'), isTrue);
    });

    testWidgets('jump to the latest appears when you are far above it', (
      t,
    ) async {
      await openThread(t, count: 38);
      expect(find.bySemanticsLabel('En yeni mesaja git'), findsNothing);
      await t.drag(find.byType(Scrollable).first, const Offset(0, 2200));
      await t.pumpAndSettle();
      final jump = find.bySemanticsLabel('En yeni mesaja git');
      expect(jump, findsOneWidget);
      await t.tap(jump);
      await t.pumpAndSettle();
      expect(_onScreen(t, 'Mesaj numara 37'), isTrue);
    });
  });
}
