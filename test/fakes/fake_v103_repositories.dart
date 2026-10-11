import 'package:atcha/features/inbox/data/inbox_repository.dart';
import 'package:atcha/features/inbox/domain/inbox_entry.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';

class FakeInboxRepository implements InboxRepository {
  @override
  Future<void> complete(InboxEntry entry) async {}

  List<InboxEntry> rows = [];
  int unseen = 0;
  int reads = 0;
  int seenCalls = 0;
  @override
  Future<List<InboxEntry>> list({InboxEntry? after, int limit = 30}) async {
    reads++;
    return rows
        .where(
          (r) =>
              after == null ||
              r.createdAt.isBefore(after.createdAt) ||
              (r.createdAt == after.createdAt && r.id < after.id),
        )
        .take(limit)
        .toList();
  }

  @override
  Future<int> unreadCount() async => unseen;
  @override
  Future<void> markSeen() async {
    seenCalls++;
    unseen = 0;
  }
}

class FakeSetEvidenceRepository implements SetEvidenceRepository {
  final Map<String, SetEvidence?> rows = {};
  int reads = 0;
  @override
  Future<SetEvidence?> forItem(String itemId) async {
    reads++;
    return rows[itemId];
  }
}
