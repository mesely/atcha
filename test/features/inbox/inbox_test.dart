import 'package:atcha/core/realtime/couple_pulse.dart';
import 'package:atcha/features/inbox/data/inbox_repository.dart';
import 'package:atcha/features/inbox/domain/inbox_entry.dart';
import 'package:atcha/features/inbox/presentation/inbox_providers.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_v103_repositories.dart';

void main() {
  test(
    'inbox pulse refreshes list and badge; unrelated pulses do not refetch',
    () async {
      final repo = FakeInboxRepository()..unseen = 2;
      final c = ProviderContainer(
        overrides: [
          sessionRepositoryProvider.overrideWithValue(
            FakeSessionRepository(TestSessions.connected()),
          ),
          inboxRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(c.dispose);
      final session = c.listen(sessionProvider, (_, _) {});
      addTearDown(session.close);
      await c.read(authUserIdProvider.future);
      await c.read(sessionProvider.future);
      final list = c.listen(inboxProvider, (_, _) {});
      final badge = c.listen(inboxUnreadProvider, (_, _) {});
      addTearDown(list.close);
      addTearDown(badge.close);
      await c.read(inboxProvider.future);
      expect(await c.read(inboxUnreadProvider.future), 2);
      final reads = repo.reads;
      c.read(pulseVersionsProvider.notifier).bump(PulseTopic.plans);
      await Future<void>.delayed(Duration.zero);
      expect(repo.reads, reads);
      repo.unseen = 3;
      repo.rows = [
        InboxEntry(
          id: 1,
          kind: 'memory_added',
          section: InboxSection.activity,
          createdAt: DateTime(2026, 10, 10),
        ),
      ];
      c.read(pulseVersionsProvider.notifier).bump(PulseTopic.inbox);
      expect(await c.read(inboxProvider.future), hasLength(1));
      expect(await c.read(inboxUnreadProvider.future), 3);
      expect(repo.reads, reads + 1);
      await repo.markSeen();
      c.invalidate(inboxUnreadProvider);
      expect(await c.read(inboxUnreadProvider.future), 0);
    },
  );
  test('exact destinations and missing-target parents share push routing', () {
    final row = InboxEntry(
      id: 1,
      kind: 'discussion_message',
      section: InboxSection.messages,
      createdAt: DateTime(2026),
      targetType: 'thread',
      targetId: 'a0000000-0000-4000-8000-000000000001',
    );
    expect(row.route, '/discussion/a0000000-0000-4000-8000-000000000001');
    final gone = InboxEntry(
      id: 1,
      kind: row.kind,
      section: row.section,
      createdAt: row.createdAt,
      targetType: row.targetType,
      targetId: row.targetId,
      available: false,
    );
    expect(gone.route, '/discuss');
  });
}
