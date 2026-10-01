import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../data/session_repository.dart';
import '../domain/session_snapshot.dart';

/// Signed-in user id; null when signed out. Follows auth state changes.
final authUserIdProvider = StreamProvider<String?>((ref) async* {
  final repo = ref.watch(sessionRepositoryProvider);
  yield repo.currentUserId;
  yield* repo.watchUserId();
});

/// The account/couple snapshot for the signed-in user, or null when signed
/// out. Starts from the cached snapshot so the app opens instantly (and
/// offline), then refreshes from the server.
final sessionProvider =
    AsyncNotifierProvider<SessionController, SessionSnapshot?>(
      SessionController.new,
    );

class SessionController extends AsyncNotifier<SessionSnapshot?> {
  @override
  Future<SessionSnapshot?> build() async {
    final userId = ref.watch(authUserIdProvider).value;
    final repo = ref.watch(sessionRepositoryProvider);
    if (userId == null) return null;
    final cached = repo.cached(userId);
    if (cached != null) {
      // Serve the cache now; refresh in the background.
      unawaited(Future.microtask(refresh));
      return cached;
    }
    return repo.fetch();
  }

  /// Re-reads the snapshot. Keeps the previous value if the refresh fails
  /// (offline), so the UI never drops back to a loading state.
  Future<void> refresh() async {
    final repo = ref.read(sessionRepositoryProvider);
    if (repo.currentUserId == null) {
      state = const AsyncData(null);
      return;
    }
    final next = await AsyncValue.guard(repo.fetch);
    if (next.hasValue || !state.hasValue) state = next;
  }
}

/// An invite code that arrived before the user could act on it (a link
/// opened while signed out or mid-onboarding). Consumed by the join flow.
final pendingInviteCodeProvider = NotifierProvider<PendingInviteCode, String?>(
  PendingInviteCode.new,
);

class PendingInviteCode extends Notifier<String?> {
  static const _key = 'invite.pending_code';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  Future<void> set(String code) async {
    state = code;
    await ref.read(sharedPreferencesProvider).setString(_key, code);
  }

  Future<void> clear() async {
    state = null;
    await ref.read(sharedPreferencesProvider).remove(_key);
  }
}
