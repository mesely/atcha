import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/couple/data/couple_repository.dart';
import 'package:atcha/features/couple/domain/connected_moment_rule.dart';
import 'package:atcha/features/couple/domain/invite.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';

void main() {
  group('normalizeInviteCode', () {
    test('uppercases and strips spaces, dashes and separators', () {
      expect(normalizeInviteCode('k7qm 2xab'), 'K7QM2XAB');
      expect(normalizeInviteCode(' K7QM-2XAB \n'), 'K7QM2XAB');
      expect(normalizeInviteCode('k7.qm_2x/ab'), 'K7QM2XAB');
    });

    test('a Turkish keyboard i or ı becomes a Latin I, never İ', () {
      expect(normalizeInviteCode('ab1i'), 'AB1I');
      expect(normalizeInviteCode('abıi'), 'ABII');
    });

    test('a pasted invite link becomes its code', () {
      expect(normalizeInviteCode('https://atcha.app/i/k7qm2xab'), 'K7QM2XAB');
      expect(normalizeInviteCode('atcha://i/K7QM2XAB'), 'K7QM2XAB');
    });

    test('keeps whatever is left: validity is the server\'s call', () {
      // 0 and O are both kept; the server decides.
      expect(normalizeInviteCode('O0O0'), 'O0O0');
      expect(normalizeInviteCode(''), '');
    });
  });

  group('isWellFormedInviteCode (checked before any request)', () {
    test('accepts the code alphabet at full length', () {
      expect(isWellFormedInviteCode('K7QM2XAB'), isTrue);
      expect(isWellFormedInviteCode(normalizeInviteCode('h3la-lx9q')), isTrue);
      for (final c in inviteCodeAlphabet.split('')) {
        expect(isWellFormedInviteCode('ABCDEFG$c'), isTrue, reason: c);
      }
    });

    test('rejects look-alikes the alphabet never uses, and wrong lengths', () {
      for (final bad in ['K7QM2XA0', 'K7QM2XA1', 'K7QM2XAO', 'K7QM2XAI']) {
        expect(isWellFormedInviteCode(bad), isFalse, reason: bad);
      }
      expect(isWellFormedInviteCode('K7QM2XA'), isFalse);
      expect(isWellFormedInviteCode('K7QM2XABC'), isFalse);
      expect(isWellFormedInviteCode(''), isFalse);
    });

    test('names the offending characters in typing order', () {
      expect(inviteCodeForbiddenChars('K0QI'), ['0', 'I']);
      expect(inviteCodeForbiddenChars(normalizeInviteCode('abıi')), ['I', 'I']);
      expect(inviteCodeForbiddenChars('K7QM'), isEmpty);
    });

    test('the alphabet matches the server: 32 symbols, no 0/O/1/I', () {
      expect(inviteCodeAlphabet.length, 32);
      expect(inviteCodeAlphabet.split('').toSet(), hasLength(32));
      for (final c in ['0', 'O', '1', 'I']) {
        expect(inviteCodeAlphabet.contains(c), isFalse, reason: c);
      }
    });
  });

  test('format, spell and link', () {
    expect(formatInviteCode('K7QM2XAB'), 'K7QM 2XAB');
    expect(formatInviteCode('K7Q'), 'K7Q');
    expect(spellInviteCode('K7Q'), 'K 7 Q');
    expect(inviteLink('K7QM2XAB').toString(), 'https://atcha.app/i/K7QM2XAB');
  });

  test('inviter first name', () {
    const preview = InvitePreview(
      inviterName: ' Hilal  Yılmaz ',
      expiresAt: null,
    );
    expect(preview.inviterFirstName, 'Hilal');
    expect(
      const InvitePreview(inviterName: '  ', expiresAt: null).inviterFirstName,
      '',
    );
  });

  group('JoinProblem', () {
    test('maps every backend outcome of preview/accept', () {
      final cases = <AppFailure, JoinProblem>{
        const BackendFailure(BackendCode.inviteInvalid): JoinProblem.invalid,
        const BackendFailure(BackendCode.inviteExpired): JoinProblem.expired,
        const BackendFailure(BackendCode.inviteOwn): JoinProblem.own,
        const BackendFailure(BackendCode.alreadyConnected):
            JoinProblem.alreadyConnected,
        const BackendFailure(BackendCode.inviteUnavailable):
            JoinProblem.unavailable,
        const BackendFailure(BackendCode.rateLimited): JoinProblem.rateLimited,
        const OfflineFailure(): JoinProblem.offline,
        const TimeoutFailure(): JoinProblem.offline,
        const UnknownFailure(): JoinProblem.unknown,
        const AuthFailure(AuthFailureKind.sessionExpired): JoinProblem.unknown,
      };
      for (final MapEntry(key: failure, value: problem) in cases.entries) {
        expect(JoinProblem.fromFailure(failure), problem, reason: '$failure');
      }
    });

    test('terminal problems end the pending code; transient ones retry', () {
      expect(
        JoinProblem.values.where((p) => p.isTerminal),
        unorderedEquals([
          JoinProblem.invalid,
          JoinProblem.malformed,
          JoinProblem.expired,
          JoinProblem.own,
          JoinProblem.alreadyConnected,
          JoinProblem.unavailable,
        ]),
      );
      expect(
        JoinProblem.values.where((p) => p.isRetryable),
        unorderedEquals([JoinProblem.offline, JoinProblem.unknown]),
      );
    });
  });

  group('firstRow', () {
    test('reads set-returning and jsonb results', () {
      expect(
        firstRow([
          {'code': 'A'},
        ]),
        {'code': 'A'},
      );
      expect(firstRow({'code': 'B'}), {'code': 'B'});
    });

    test('anything else is a contract break', () {
      expect(() => firstRow([]), throwsA(isA<UnknownFailure>()));
      expect(() => firstRow(null), throwsA(isA<UnknownFailure>()));
      expect(() => firstRow('x'), throwsA(isA<UnknownFailure>()));
    });
  });

  group('connected moment rule', () {
    final now = DateTime(2026, 10, 1, 10);
    final solo = TestSessions.solo();
    final active = FlowSessions.justConnected();

    test('shows when the couple turns active while watching', () {
      expect(
        shouldShowConnectedMoment(
          previous: solo,
          next: active,
          seen: false,
          now: now,
        ),
        isTrue,
      );
    });

    test('never twice for the same couple', () {
      expect(
        shouldShowConnectedMoment(
          previous: solo,
          next: active,
          seen: true,
          now: now,
        ),
        isFalse,
      );
    });

    test('not for a couple that was already active, or another user', () {
      expect(
        shouldShowConnectedMoment(
          previous: active,
          next: active,
          seen: false,
          now: now,
        ),
        isFalse,
      );
      final someoneElse = SessionSnapshot(
        userId: 'u-other',
        displayName: 'Ece',
        onboarded: true,
        allowFlirty: false,
        couple: solo.couple,
      );
      expect(
        shouldShowConnectedMoment(
          previous: someoneElse,
          next: active,
          seen: false,
          now: now,
        ),
        isFalse,
      );
    });

    test('first snapshot of a run: only a fresh, unseen link', () {
      bool firstLook(DateTime connectedAt) => shouldShowConnectedMoment(
        previous: null,
        next: FlowSessions.justConnected(connectedAt: connectedAt),
        seen: false,
        now: now,
      );
      expect(firstLook(now.subtract(const Duration(hours: 3))), isTrue);
      expect(firstLook(now.subtract(const Duration(days: 3))), isFalse);
      expect(
        shouldShowConnectedMoment(
          previous: null,
          next: TestSessions.connected(),
          seen: false,
          now: now,
        ),
        isFalse,
        reason: 'linked a month ago (fresh install, other device)',
      );
    });

    test('solo or signed out never shows', () {
      expect(
        shouldShowConnectedMoment(
          previous: null,
          next: solo,
          seen: false,
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldShowConnectedMoment(
          previous: solo,
          next: null,
          seen: false,
          now: now,
        ),
        isFalse,
      );
    });
  });

  group('daysTogether', () {
    test('counts calendar days', () {
      expect(daysTogether(DateTime(2023, 5, 14), DateTime(2026, 10, 2)), 1238);
      expect(daysTogether(DateTime(2026, 10, 2), DateTime(2026, 10, 2, 23)), 1);
    });

    test('is not thrown off by a DST change', () {
      // Europe: clocks go back on 25 Oct 2026; local midnights are 25 h apart.
      expect(
        daysTogether(DateTime(2026, 10, 24), DateTime(2026, 10, 26, 0, 30)),
        3,
      );
    });

    test('a future start date counts as today', () {
      expect(daysTogether(DateTime(2026, 10, 3), DateTime(2026, 10, 2)), 0);
    });
  });
}
