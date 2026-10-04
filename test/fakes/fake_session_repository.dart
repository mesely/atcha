import 'dart:async';

import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';

/// In-memory [SessionRepository] for widget tests and screen renders.
class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository([this.snapshot]);

  /// What `fetch` returns; null means signed out.
  SessionSnapshot? snapshot;
  int fetchCount = 0;
  final _users = StreamController<String?>.broadcast();

  void emit(SessionSnapshot? next) {
    snapshot = next;
    _users.add(next?.userId);
  }

  @override
  String? get currentUserId => snapshot?.userId;

  @override
  Stream<String?> watchUserId() => _users.stream;

  /// When set, [fetch] waits for it (the app's launch / splash state).
  Completer<void>? fetchGate;

  /// Called on every [fetch] with the new [fetchCount], before it reads
  /// [snapshot] (a test can change what this read returns).
  void Function(int count)? onFetch;

  @override
  Future<SessionSnapshot> fetch() async {
    fetchCount++;
    onFetch?.call(fetchCount);
    await fetchGate?.future;
    final s = snapshot;
    if (s == null) throw StateError('signed out');
    return s;
  }

  @override
  SessionSnapshot? cached(String userId) => null;

  /// Arguments of the last [completeOnboarding] call.
  ({
    String displayName,
    DateTime? relationshipStart,
    bool? longDistance,
    String? timezone,
  })?
  completedWith;

  /// Thrown by the next [completeOnboarding] (then cleared).
  Object? onboardingError;

  @override
  Future<void> completeOnboarding({
    required String displayName,
    DateTime? relationshipStart,
    bool? longDistance,
    String? timezone,
  }) async {
    final error = onboardingError;
    if (error != null) {
      onboardingError = null;
      throw error;
    }
    completedWith = (
      displayName: displayName,
      relationshipStart: relationshipStart,
      longDistance: longDistance,
      timezone: timezone,
    );
    final s = snapshot!;
    snapshot = SessionSnapshot(
      userId: s.userId,
      displayName: displayName,
      onboarded: true,
      allowFlirty: s.allowFlirty,
      couple: s.couple,
      partner: s.partner,
      pendingInvite: s.pendingInvite,
    );
  }

  @override
  Future<void> signOut() async => emit(null);
}

/// Canonical test couple: Selman (you) and Hilal (partner).
abstract final class TestSessions {
  static const me = 'u-selman';
  static const partnerId = 'u-hilal';

  static SessionSnapshot connected({bool onboarded = true}) => SessionSnapshot(
    userId: me,
    displayName: 'Selman',
    onboarded: onboarded,
    allowFlirty: false,
    couple: CoupleInfo(
      id: 'c-1',
      status: CoupleStatus.active,
      timezone: 'Europe/Istanbul',
      relationshipStart: DateTime(2023, 5, 14),
      connectedAt: DateTime(2026, 9, 2),
    ),
    partner: const Person(id: partnerId, displayName: 'Hilal'),
  );

  static SessionSnapshot solo({bool onboarded = true}) => SessionSnapshot(
    userId: me,
    displayName: onboarded ? 'Selman' : '',
    onboarded: onboarded,
    allowFlirty: false,
    couple: const CoupleInfo(
      id: 'c-solo',
      status: CoupleStatus.solo,
      timezone: 'Europe/Istanbul',
    ),
  );
}
