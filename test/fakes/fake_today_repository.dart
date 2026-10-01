import 'dart:async';

import 'package:atcha/features/today/data/today_repository.dart';
import 'package:atcha/features/today/domain/today_payload.dart';

/// In-memory [TodayRepository]: returns [payload], or throws [error].
class FakeTodayRepository implements TodayRepository {
  FakeTodayRepository({this.payload, this.cache, this.error});

  TodayPayload? payload;

  /// What `cached` returns (the last good copy on the device).
  TodayPayload? cache;
  Object? error;

  /// When set, `fetch` waits for it (to hold the loading state).
  Completer<void>? gate;
  int fetchCount = 0;
  String? lastTimezone;

  @override
  Future<TodayPayload> fetch({required String userId, String? timezone}) async {
    fetchCount++;
    lastTimezone = timezone;
    final g = gate;
    if (g != null) await g.future;
    final e = error;
    if (e != null) throw e;
    return payload!;
  }

  @override
  TodayPayload? cached(String userId) => cache;
}
