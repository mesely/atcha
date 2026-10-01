import 'dart:async';

import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/today/data/today_repository.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/fake_session_repository.dart';

/// Answers each fetch with the next completer, so a test decides the order
/// in which overlapping requests come back.
class _OrderedTodayRepository implements TodayRepository {
  final requests = <Completer<TodayPayload>>[];

  @override
  Future<TodayPayload> fetch({required String userId, String? timezone}) {
    final c = Completer<TodayPayload>();
    requests.add(c);
    return c.future;
  }

  @override
  TodayPayload? cached(String userId) => null;
}

void main() {
  // Found while chasing a flicker in the real-backend E2E run: Today
  // refreshes overlap (back from the answer screen, delivery reported,
  // pull, resume), and the last response to arrive won even when it was
  // the oldest request.
  test(
    'an older refresh that lands last does not overwrite a newer one',
    () async {
      final repo = _OrderedTodayRepository();
      final container = ProviderContainer(
        overrides: [
          sessionRepositoryProvider.overrideWithValue(
            FakeSessionRepository(TestSessions.connected()),
          ),
          todayRepositoryProvider.overrideWithValue(repo),
          deviceTimezoneProvider.overrideWith((ref) async => null),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(todayControllerProvider, (_, _) {});
      addTearDown(sub.close);

      // First load.
      while (repo.requests.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      repo.requests.single.complete(Fixtures.todayPayload());
      await container.read(todayControllerProvider.future);

      final notifier = container.read(todayControllerProvider.notifier);
      final older = notifier.refresh();
      final newer = notifier.refresh();
      while (repo.requests.length < 3) {
        await Future<void>.delayed(Duration.zero);
      }
      final stale = Fixtures.todayPayload(openCount: 1);
      final fresh = Fixtures.todayPayload(openCount: 7);
      repo.requests[2].complete(fresh);
      await newer;
      repo.requests[1].complete(stale);
      await older;

      expect(
        container.read(todayControllerProvider).value!.payload.openCount,
        7,
      );
    },
  );
}
