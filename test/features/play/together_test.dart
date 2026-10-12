import 'package:atcha/core/realtime/couple_pulse.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/inbox/data/inbox_repository.dart';
import 'package:atcha/features/inbox/presentation/inbox_screen.dart';
import 'package:atcha/features/inbox/presentation/widgets/together_row.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/together.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_v103_repositories.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

SessionSummary _round(
  String id, {
  String game = 'predict',
  int mine = 0,
  int partner = 0,
  bool byMe = false,
  DateTime? at,
  bool done = false,
}) => SessionSummary(
  id: id,
  gameTypeId: game,
  total: 5,
  myAnswered: mine,
  partnerAnswered: partner,
  createdAt: at ?? DateTime(2026, 10, 2, 9),
  lastMeaningfulAt: mine + partner > 0 ? at ?? DateTime(2026, 10, 2, 9) : null,
  partnerActionAt: partner > 0 ? at ?? DateTime(2026, 10, 2, 9) : null,
  completedAt: done ? DateTime(2026, 10, 2, 9, 30) : null,
  createdByMe: byMe,
);

void main() {
  group('togetherActivities', () {
    final now = DateTime(2026, 10, 2, 10);

    test('whose move it is, your turn first, finished and stale ones out', () {
      final list = togetherActivities(
        rounds: [
          _round('mine-done', mine: 5, partner: 1, byMe: true),
          _round('partner-started', game: 'who_more', partner: 5),
          _round('finished', done: true, mine: 5, partner: 5),
          _round('old', at: now.subtract(const Duration(days: 30))),
          _round('unknown-family', game: 'nope'),
        ],
        guides: [
          GuideSessionSummary(
            id: 'g1',
            guideId: 'g',
            total: 2,
            myAnswered: 2,
            partnerAnswered: 2,
            createdAt: DateTime(2026, 10, 2, 8),
            lastMeaningfulAt: DateTime(2026, 10, 2, 8),
            partnerActionAt: DateTime(2026, 10, 2, 8),
          ),
        ],
        catalog: PlayFixtures.catalog(),
        now: now,
      );
      expect(
        [for (final a in list) a.id],
        ['mine-done', 'partner-started', 'g1'],
      );
      expect(list[1].state, TogetherState.partnerStarted);
      expect(list[1].kind, TogetherKind.quiz);
      expect(list[2].state, TogetherState.resultsReady);
      expect(list[2].kind, TogetherKind.guide);
      expect(list[0].state, TogetherState.partnerNext);
    });
  });

  group('Inbox: Sıra sende', () {
    testWidgets('a partner-started round is easy to find and opens it', (
      tester,
    ) async {
      final play = FakePlayRepository(
        summaries: [_round('r1', partner: 5, at: DateTime(2026, 10, 2, 9))],
      );
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit(play: play).overrides(),
            inboxRepositoryProvider.overrideWithValue(FakeInboxRepository()),
          ],
          child: const InboxScreen(),
        ),
      );
      await tester.pumpAndSettle();
      // The rows stand on their own (no "Birlikte devam edin" header since
      // the 1.0.4 inbox).
      expect(find.byType(TogetherRow), findsOneWidget);
      expect(find.textContaining('başlattı · Sıra sende'), findsOneWidget);
      // No database-style metadata.
      expect(find.textContaining('/5'), findsNothing);
    });

    testWidgets('appears live through the pulse and leaves when finished', (
      tester,
    ) async {
      final play = FakePlayRepository();
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit(play: play).overrides(),
            inboxRepositoryProvider.overrideWithValue(FakeInboxRepository()),
          ],
          child: const InboxScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TogetherRow), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(InboxScreen)),
      );
      play.summaries = [_round('r2', partner: 5, at: DateTime(2026, 10, 2, 9))];
      container.read(pulseVersionsProvider.notifier).bump(PulseTopic.sessions);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(TogetherRow), findsOneWidget);

      play.summaries = [_round('r2', mine: 5, partner: 5, done: true)];
      container.read(pulseVersionsProvider.notifier).bump(PulseTopic.sessions);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(TogetherRow), findsNothing);
    });
  });
}
