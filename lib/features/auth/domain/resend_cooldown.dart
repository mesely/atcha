import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/time/clock.dart';

/// Counts down until another sign-in code may be requested.
///
/// Time comes from [clock] rather than from counting ticks, so the number
/// stays right after the app spends a while in the background; the timer
/// only schedules repaints.
class ResendCooldown extends ChangeNotifier {
  ResendCooldown({required Clock clock, this.length = defaultLength})
    // A named parameter can't be private, so no initializing formal.
    // ignore: prefer_initializing_formals
    : _clock = clock;

  /// Matches `auth.email.max_frequency` in `supabase/config.toml`.
  static const defaultLength = Duration(seconds: 60);

  final Clock _clock;
  final Duration length;
  DateTime? _endsAt;
  Timer? _ticker;

  /// Whole seconds left, rounded up; 0 when a new code may be sent.
  int get secondsLeft {
    final endsAt = _endsAt;
    if (endsAt == null) return 0;
    final left = endsAt.difference(_clock());
    if (left <= Duration.zero) return 0;
    return (left.inMilliseconds / 1000).ceil();
  }

  bool get isActive => secondsLeft > 0;

  void start() {
    _endsAt = _clock().add(length);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void _tick() {
    if (!isActive) {
      _ticker?.cancel();
      _ticker = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
