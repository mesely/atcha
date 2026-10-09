import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/failure.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/session_controller.dart';
import '../data/today_repository.dart';
import '../domain/today_payload.dart';

/// What Today shows: the payload and how fresh it is.
@immutable
class TodayView {
  const TodayView({
    required this.payload,
    this.fromCache = false,
    this.lastError,
  });

  final TodayPayload payload;

  /// Served from the device cache; a refresh hasn't succeeded yet.
  final bool fromCache;

  /// Why the last refresh failed, while older data stays on screen.
  final AppFailure? lastError;

  /// The last refresh failed for lack of a connection.
  bool get offline =>
      lastError is OfflineFailure || lastError is TimeoutFailure;
}

final todayControllerProvider =
    AsyncNotifierProvider<TodayController, TodayView>(
      TodayController.new,
      retry: (_, _) => null,
    );

/// Loads Today: the cached copy first (instant, offline-safe), then the
/// server. A failed refresh never replaces content with an error.
class TodayController extends AsyncNotifier<TodayView> {
  @override
  Future<TodayView> build() async {
    final userId = await ref.watch(
      sessionProvider.selectAsync((s) => s?.userId),
    );
    if (userId == null) throw const AuthFailure(AuthFailureKind.sessionExpired);
    // The partner answered, a round moved, or the couple's Atcha+ access
    // changed: re-read in place (what is on screen stays until it lands).
    void onPulse(int? _, int _) => unawaited(refresh());
    ref
      ..listen(pulseProvider(PulseTopic.today), onPulse)
      ..listen(pulseProvider(PulseTopic.access), onPulse);
    ref.listen(entitlementProvider, (previous, next) {
      if (previous?.value != null &&
          next.value != null &&
          previous?.value?.access != next.value?.access) {
        unawaited(refresh());
      }
    });
    final cached = ref.read(todayRepositoryProvider).cached(userId);
    if (cached != null) {
      unawaited(Future.microtask(refresh));
      return TodayView(payload: cached, fromCache: true);
    }
    return TodayView(payload: await _fetch(userId));
  }

  Future<TodayPayload> _fetch(String userId) async {
    final timezone = await ref.read(deviceTimezoneProvider.future);
    return ref
        .read(todayRepositoryProvider)
        .fetch(userId: userId, timezone: timezone);
  }

  /// Bumped by every refresh; only the newest one may write the state.
  int _generation = 0;

  /// Re-reads Today. Keeps what is on screen if it fails.
  ///
  /// Refreshes overlap (returning from the answer screen, the outbox
  /// reporting delivery, pull-to-refresh, resume). A slower, older response
  /// must not overwrite a newer one: one fetched before the answer landed
  /// would put "Cevapla" back on a question already answered.
  Future<void> refresh() async {
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId == null) return;
    final generation = ++_generation;
    bool stale() => !ref.mounted || generation != _generation;
    try {
      final payload = await _fetch(userId);
      if (!stale()) state = AsyncData(TodayView(payload: payload));
    } on Object catch (e) {
      if (stale()) return;
      final failure = mapError(e);
      final current = state.value;
      state = current == null
          ? AsyncError(failure, StackTrace.current)
          : AsyncData(
              TodayView(
                payload: current.payload,
                fromCache: current.fromCache,
                lastError: failure,
              ),
            );
    }
  }
}
