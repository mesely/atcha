import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/saved/domain/saved_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';

void main() {
  test(
    'SavedItem.fromJson carries the prompt, both answers and the outcome',
    () {
      final s = Round4Fixtures.savedItem();
      expect(s.id, 'saved-1');
      expect(s.itemId, 'item-1');
      expect(s.kind, ActivityKind.daily);
      expect(s.day, DateTime(2026, 10));
      expect(s.item.presentation, DailyPresentation.wouldYouRather);
      expect(s.item.format, AnswerFormat.binary);
      expect(s.item.option('a')!.label.resolve('tr'), 'Kahvaltı');
      expect(s.item.status.revealed, isTrue);
      expect(s.mine!.value, const ChoiceAnswer('a'));
      expect(s.partner!.value, const ChoiceAnswer('a'));
      expect(s.outcome!.same, isTrue);
      expect(s.savedByMe, isTrue);
      expect(s.savedAt, DateTime.utc(2026, 10, 1, 20));
    },
  );

  test('kinds, missing answers and the page cursor', () {
    final g = SavedItem.fromJson({
      ...Round4Fixtures.savedJson(kind: 'guide'),
      'mine': null,
      'outcome': null,
    });
    expect(g.kind, ActivityKind.guide);
    expect(g.guideId, 'g_uc_guzel_sey');
    expect(g.mine, isNull);
    expect(g.outcome, isNull);
    expect(
      SavedItem.fromJson(Round4Fixtures.savedJson(kind: 'custom')).kind,
      ActivityKind.custom,
    );
    expect(SavedCursor.after(const []), isNull);
    final c = SavedCursor.after([Round4Fixtures.savedItem()])!;
    expect(c.beforeId, 'saved-1');
    expect(c.before, DateTime.utc(2026, 10, 1, 20));
  });

  test('FakeSavedItemsRepository pages by (saved_at, id) and refuses what the server refuses', () async {
    final repo = FakeSavedItemsRepository(
      items: [
        for (var i = 0; i < 5; i++)
          SavedItem.fromJson(
            Round4Fixtures.savedJson(id: 's$i', itemId: 'i$i'),
          ),
      ],
      savable: {'revealed'},
    );
    final seen = <String>[];
    SavedCursor? cursor;
    while (true) {
      final page = await repo.list(cursor: cursor, limit: 2);
      if (page.isEmpty) break;
      seen.addAll(page.map((s) => s.id));
      cursor = SavedCursor.after(page);
    }
    expect(seen, ['s0', 's1', 's2', 's3', 's4']);
    expect(await repo.setSaved('revealed', saved: true), isTrue);
    await expectLater(
      repo.setSaved('sealed', saved: true),
      throwsA(const BackendFailure(BackendCode.notFound)),
    );
    expect(await repo.setSaved('i0', saved: false), isFalse);
    expect(repo.items, hasLength(4));
  });
}
