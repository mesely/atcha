import 'package:atcha/features/memories/data/memory_repository.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/presentation/memory_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_space_repositories.dart';

void main() {
  test(
    'memory pages preserve all 64 rows with equal dates, then stop',
    () async {
      final env = RitualEnv();
      await env.init();
      final repo = FakeMemoryRepository({
        for (var i = 0; i < 64; i++)
          'm${i.toString().padLeft(3, '0')}': Memory(
            id: 'm${i.toString().padLeft(3, '0')}',
            title: 'Memory $i',
            happenedOn: DateTime(2026, 10),
            category: MemoryCategory.other,
            photos: const [],
          ),
      });
      final c = ProviderContainer.test(
        overrides: [
          ...env.overrides,
          memoryRepositoryProvider.overrideWithValue(repo),
        ],
      );
      expect(await c.read(memoriesProvider.future), hasLength(30));
      final controller = c.read(memoriesProvider.notifier);
      await controller.loadMore();
      expect(c.read(memoriesProvider).value, hasLength(60));
      await controller.loadMore();
      final rows = c.read(memoriesProvider).value!;
      expect(rows, hasLength(64));
      expect(rows.map((m) => m.id).toSet(), hasLength(64));
      expect(controller.hasMore, false);
      await controller.loadMore();
      expect(c.read(memoriesProvider).value, hasLength(64));
    },
  );
}
