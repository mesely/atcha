import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/couple/domain/invite.dart';
import 'package:atcha/features/couple/presentation/join_flow.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_flow_repositories.dart';

void main() {
  late FakeCoupleRepository repo;
  late JoinFlow flow;
  late List<JoinState> seen;

  setUp(() {
    repo = FakeCoupleRepository();
    flow = JoinFlow(() => repo);
    seen = [];
    flow.addListener(() => seen.add(flow.value));
  });

  tearDown(() => flow.dispose());

  test('preview → ready → accept → joined', () async {
    await flow.preview('h3la-lx9q');
    expect(repo.previewed, ['H3LALX9Q'], reason: 'normalized before sending');
    expect(seen.map((s) => s.runtimeType), [JoinPreviewing, JoinReady]);
    expect((flow.value as JoinReady).preview.inviterName, 'Hilal');

    final result = await flow.accept();
    expect(result?.coupleId, 'c-joined');
    expect(repo.accepted, ['H3LALX9Q']);
    expect(flow.value, isA<JoinJoined>());
  });

  test('an unknown code fails the preview as invalid', () async {
    await flow.preview('ZZZZ9999');
    final state = flow.value as JoinFailed;
    expect(state.problem, JoinProblem.invalid);
    expect(state.preview, isNull);
    expect(await flow.accept(), isNull, reason: 'nothing to accept');
  });

  test(
    'something that cannot be a code fails locally, without a request',
    () async {
      for (final typo in [
        'H3LALX90',
        'h3la-lx9o',
        'H3LALX9',
        'H3LALX9QQ',
        '',
      ]) {
        await flow.preview(typo);
        final state = flow.value as JoinFailed;
        expect(state.problem, JoinProblem.malformed, reason: typo);
        expect(state.problem.isTerminal, isTrue);
      }
      expect(
        repo.previewed,
        isEmpty,
        reason: 'typos never burn a server attempt',
      );
      expect(seen.whereType<JoinPreviewing>(), isEmpty);
    },
  );

  test('a failed accept keeps the preview; retry accepts again', () async {
    await flow.preview('H3LALX9Q');
    repo.acceptFailure = const OfflineFailure();
    expect(await flow.accept(), isNull);
    final failed = flow.value as JoinFailed;
    expect(failed.problem, JoinProblem.offline);
    expect(failed.preview?.inviterName, 'Hilal');

    repo.acceptFailure = null;
    await flow.retry();
    expect(flow.value, isA<JoinJoined>());
    expect(repo.accepted, hasLength(2));
    expect(repo.previewed, hasLength(1), reason: 'no second preview');
  });

  test('a failed preview retries the preview', () async {
    repo.previewFailure = const OfflineFailure();
    await flow.preview('H3LALX9Q');
    repo.previewFailure = null;
    await flow.retry();
    expect(flow.value, isA<JoinReady>());
    expect(repo.previewed, hasLength(2));
  });

  test('restored spaces are reported', () async {
    repo.restored = true;
    await flow.preview('H3LALX9Q');
    expect((await flow.accept())?.restored, isTrue);
  });

  test('a preview overtaken by a newer one is dropped', () async {
    repo.previewGate = Completer<void>();
    final first = flow.preview('ZZZZ9999');
    repo.invites['R4TW9HNC'] = 'Ece';
    final gate = repo.previewGate!;
    repo.previewGate = null;
    final second = flow.preview('R4TW9HNC');
    await second;
    gate.complete();
    await first;
    expect((flow.value as JoinReady).preview.inviterName, 'Ece');
  });

  test('fail() and reset() need no server', () {
    flow.fail('H3LALX9Q', JoinProblem.alreadyConnected);
    expect((flow.value as JoinFailed).problem, JoinProblem.alreadyConnected);
    flow.reset();
    expect(flow.value, isA<JoinIdle>());
    expect(repo.previewed, isEmpty);
  });

  test('results arriving after dispose are ignored', () async {
    final local = JoinFlow(() => repo);
    repo.previewGate = Completer<void>();
    final pending = local.preview('H3LALX9Q');
    local.dispose();
    repo.previewGate!.complete();
    await pending; // would throw if it touched the disposed notifier
  });
}
