import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/data/answer_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Found by the real-backend E2E run (test_e2e/adversary_test.dart): opening
// `/answer/not-a-uuid` (a mangled notification or link) reached Postgres,
// whose uuid cast error surfaced as "Bir aksilik oldu … Tekrar dene" with a
// retry that could never work. It is simply not found, and asks nothing of
// the server.
void main() {
  test('item ids are UUIDs', () {
    expect(isItemId('40a21acc-58c7-4e1c-85b0-b1fa553bd70b'), isTrue);
    expect(isItemId('40A21ACC-58C7-4E1C-85B0-B1FA553BD70B'), isTrue);
    expect(isItemId('not-a-uuid'), isFalse);
    expect(isItemId(''), isFalse);
    expect(isItemId("1' or '1'='1"), isFalse);
  });

  test('a non-UUID item id is not found, without a request', () async {
    // A client whose every request would fail differently (nothing listens
    // on port 9), so only the early answer can produce not_found.
    final client = SupabaseClient('http://127.0.0.1:9', 'anon');
    addTearDown(client.dispose);
    final repo = SupabaseAnswerRepository(client);
    for (final call in [
      () => repo.fetchItem('not-a-uuid'),
      () => repo.fetchStatus('not-a-uuid'),
    ]) {
      await expectLater(
        call(),
        throwsA(
          isA<BackendFailure>().having(
            (f) => f.code,
            'code',
            BackendCode.notFound,
          ),
        ),
      );
    }
  });
}
