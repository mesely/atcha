import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/konus_row.dart';
import 'package:atcha/features/inbox/presentation/widgets/inbox_line.dart';
import 'package:atcha/features/inbox/presentation/widgets/together_row.dart';
import 'package:atcha/features/play/domain/together.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_together_repository.dart';
import '../../helpers/pump.dart';

String _iso(Duration ago) =>
    Fixtures.now.subtract(ago).toUtc().toIso8601String();

DiscussionSummary _row({
  Duration? partnerActed,
  Duration? messageAgo,
  bool messageMine = true,
  int unread = 0,
}) => DiscussionSummary.fromJson({
  'id': 'a1',
  'kind': 'daily',
  'category': 'question',
  'day': '2026-10-01',
  'at': partnerActed == null ? null : _iso(partnerActed),
  'latest_partner_action_at': partnerActed == null ? null : _iso(partnerActed),
  'prompt': const {'tr': 'Birlikte en çok güldüğümüz an?'},
  'total': 1,
  'my_answered': 1,
  'partner_answered': 1,
  'revealed': 1,
  'message_count': messageAgo == null ? 0 : 3,
  'last_message': messageAgo == null
      ? null
      : {
          'body': 'Bunu çok sevdim',
          'mine': messageMine,
          'at': _iso(messageAgo),
        },
  'unread': unread > 0,
  'unread_count': unread,
});

void main() {
  group('every list row has the time at its top right', () {
    Future<void> pump(WidgetTester t, Widget child) async {
      final env = RitualEnv(
        extra: [
          togetherRepositoryProvider.overrideWithValue(
            FakeTogetherRepository(),
          ),
        ],
      );
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          Scaffold(
            body: Padding(padding: const EdgeInsets.all(24), child: child),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    /// The time sits at the row's right edge, in its upper half, level with
    /// (or above) the row's second line and never under anything.
    void expectTopRight(
      WidgetTester t, {
      required Finder time,
      required Finder row,
      required Finder title,
    }) {
      final rowRect = t.getRect(row);
      final at = t.getRect(time);
      expect(at.right, greaterThan(rowRect.right - 8), reason: 'right edge');
      expect(at.top - rowRect.top, lessThan(26), reason: 'upper part');
      expect(
        at.center.dy,
        lessThan(rowRect.center.dy),
        reason: 'above the middle of the row',
      );
      expect(at.left, greaterThan(t.getRect(title).right - 1));
    }

    testWidgets('a conversation row: time right, title left', (t) async {
      await pump(
        t,
        KonusRow(
          summary: _row(
            partnerActed: const Duration(minutes: 25),
            messageAgo: const Duration(minutes: 5),
          ),
          onOpen: () {},
        ),
      );
      expectTopRight(
        t,
        time: find.byKey(const ValueKey('konus-time')),
        row: find.byType(KonusRow),
        title: find.text('Birlikte en çok güldüğümüz an?'),
      );
    });

    testWidgets('an open round in "Sıra sende": the same', (t) async {
      await pump(
        t,
        TogetherRow(
          activity: TogetherActivity(
            id: 'g1',
            kind: TogetherKind.game,
            title: const LocalizedText({'tr': 'Kim daha çok?'}),
            state: TogetherState.partnerStarted,
            at: Fixtures.now.subtract(const Duration(minutes: 4)),
            gameTypeId: 'who_more',
          ),
          partnerName: 'Hilal',
          onPressed: () {},
        ),
      );
      expectTopRight(
        t,
        time: find.byKey(const ValueKey('together-time')),
        row: find.byType(InboxLine),
        title: find.text('Kim daha çok?'),
      );
      // What it says about whose move it is sits under the title, not beside
      // the time.
      expect(
        t.getRect(find.textContaining('Hilal')).top,
        greaterThan(t.getRect(find.text('Kim daha çok?')).bottom - 1),
      );
    });
  });

  group('the time is written as a chat list writes it', () {
    testWidgets('the clock today, "Dün", the weekday, then the date', (
      t,
    ) async {
      final env = RitualEnv();
      await env.init();
      late AppLocalizations l10n;
      await pumpScreen(
        t,
        env.scope(
          Builder(
            builder: (context) {
              l10n = context.l10n;
              return const SizedBox();
            },
          ),
        ),
      );
      final now = DateTime(2026, 10, 24, 21, 30);
      expect(konusTime(DateTime(2026, 10, 24, 21, 8), now, l10n), '21:08');
      expect(konusTime(DateTime(2026, 10, 23, 19, 30), now, l10n), 'Dün');
      expect(konusTime(DateTime(2026, 10, 18, 12), now, l10n), 'Pazar');
      expect(konusTime(DateTime(2026, 10, 2, 12), now, l10n), '2 Eki');
    });
  });

  group('the time is the latest thing that happened', () {
    test('the last of your partner, the last message and your own', () {
      final mine = _row(
        partnerActed: const Duration(minutes: 25),
        messageAgo: const Duration(minutes: 5),
      );
      expect(Fixtures.now.difference(mine.lastActivityAt!).inMinutes, 5);
      final theirs = _row(
        partnerActed: const Duration(minutes: 3),
        messageAgo: const Duration(minutes: 40),
        messageMine: false,
      );
      expect(Fixtures.now.difference(theirs.lastActivityAt!).inMinutes, 3);
      // Nothing said: when it was last answered.
      final quiet = _row(partnerActed: const Duration(hours: 2));
      expect(Fixtures.now.difference(quiet.lastActivityAt!).inHours, 2);
      expect(_row().lastActivityAt, isNotNull, reason: 'falls back to its day');
    });

    testWidgets('you spoke last: the row says so, not your partner\'s time', (
      t,
    ) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          Scaffold(
            body: KonusRow(
              summary: _row(
                partnerActed: const Duration(minutes: 25),
                messageAgo: const Duration(minutes: 5),
              ),
              onOpen: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      // 09:25 (the message) and not 09:05 (your partner's action).
      expect(find.text('09:25'), findsOneWidget);
      expect(find.text('09:05'), findsNothing);
    });
  });

  group('unread to read', () {
    testWidgets('the dot shrinks away and the two of you take its place', (
      t,
    ) async {
      final env = RitualEnv();
      await env.init();
      final unread = ValueNotifier<bool>(true);
      addTearDown(unread.dispose);
      await pumpScreen(
        t,
        env.scope(
          Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: unread,
              builder: (context, isUnread, _) => KonusRow(
                key: const ValueKey('row'),
                summary: _row(
                  partnerActed: const Duration(minutes: 25),
                  messageAgo: const Duration(minutes: 5),
                  messageMine: false,
                ).copyWith(unread: isUnread, unreadCount: 0),
                onOpen: () {},
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final dot = find.byKey(const ValueKey('konus-unread-dot'));
      expect(dot, findsOneWidget);
      expect(t.getSize(dot).width, 9);
      expect(find.byKey(const ValueKey('konus-pair')), findsNothing);
      // Read: the very same row, nothing new.
      unread.value = false;
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      final scale = t
          .widget<ScaleTransition>(
            find
                .ancestor(of: dot, matching: find.byType(ScaleTransition))
                .first,
          )
          .scale
          .value;
      expect(scale, lessThan(1), reason: 'shrinking');
      expect(scale, greaterThan(0), reason: 'not gone at once');
      await t.pumpAndSettle();
      expect(dot, findsNothing, reason: 'gone');
      expect(find.byKey(const ValueKey('konus-pair')), findsOneWidget);
    });
  });
}
