import 'package:flutter/foundation.dart';

import '../../../core/supabase/failure.dart';
import '../data/couple_repository.dart';
import '../domain/invite.dart';

/// Where joining someone's invite stands.
///
///   idle → previewing → ready → accepting → joined
///            ↘ failed      ↘ failed
sealed class JoinState {
  const JoinState();
}

final class JoinIdle extends JoinState {
  const JoinIdle();
}

final class JoinPreviewing extends JoinState {
  const JoinPreviewing(this.code);

  final String code;
}

/// The server confirmed whose invite this is; waiting for "Katıl".
final class JoinReady extends JoinState {
  const JoinReady(this.code, this.preview);

  final String code;
  final InvitePreview preview;
}

final class JoinAccepting extends JoinState {
  const JoinAccepting(this.code, this.preview);

  final String code;
  final InvitePreview preview;
}

final class JoinJoined extends JoinState {
  const JoinJoined(this.code, this.preview, this.result);

  final String code;
  final InvitePreview preview;
  final JoinResult result;
}

final class JoinFailed extends JoinState {
  const JoinFailed(this.code, this.problem, {this.preview});

  final String code;
  final JoinProblem problem;

  /// Set when the failure happened while accepting, so a retry accepts
  /// again instead of previewing.
  final InvitePreview? preview;
}

/// Drives one join attempt against [CoupleRepository]. Results of requests
/// that were overtaken (the user edited the code meanwhile) are dropped.
///
/// The repository is resolved on first use, so a flow that never needs the
/// server (already connected, signed out) never touches it.
class JoinFlow extends ValueNotifier<JoinState> {
  JoinFlow(CoupleRepository Function() repository)
    : _resolve = repository,
      super(const JoinIdle());

  final CoupleRepository Function() _resolve;
  late final CoupleRepository _repo = _resolve();
  int _generation = 0;
  bool _disposed = false;

  bool get busy => value is JoinPreviewing || value is JoinAccepting;

  /// Looks up whose invite [rawCode] is. Something that can't be a code
  /// fails right away, without a request.
  Future<void> preview(String rawCode) async {
    final code = normalizeInviteCode(rawCode);
    if (!isWellFormedInviteCode(code)) {
      fail(code, JoinProblem.malformed);
      return;
    }
    final generation = ++_generation;
    value = JoinPreviewing(code);
    try {
      final preview = await _repo.previewInvite(code);
      if (_stale(generation)) return;
      value = JoinReady(code, preview);
    } on Object catch (e) {
      if (_stale(generation)) return;
      value = JoinFailed(code, JoinProblem.fromFailure(mapError(e)));
    }
  }

  /// Joins the previewed invite. Returns the result, or null on failure
  /// (the state says why).
  Future<JoinResult?> accept() async {
    final (code, preview) = switch (value) {
      JoinReady(:final code, :final preview) => (code, preview),
      JoinFailed(:final code, preview: final InvitePreview preview) => (
        code,
        preview,
      ),
      _ => (null, null),
    };
    if (code == null || preview == null) return null;
    final generation = ++_generation;
    value = JoinAccepting(code, preview);
    try {
      final result = await _repo.acceptInvite(code);
      if (_stale(generation)) return null;
      value = JoinJoined(code, preview, result);
      return result;
    } on Object catch (e) {
      if (_stale(generation)) return null;
      value = JoinFailed(
        code,
        JoinProblem.fromFailure(mapError(e)),
        preview: preview,
      );
      return null;
    }
  }

  /// Repeats whatever failed: accepting when a preview exists, otherwise
  /// previewing.
  Future<void> retry() async {
    final state = value;
    if (state is! JoinFailed) return;
    if (state.preview != null) {
      await accept();
    } else {
      await preview(state.code);
    }
  }

  /// Fails without asking the server (e.g. the user is already linked).
  void fail(String code, JoinProblem problem) {
    ++_generation;
    value = JoinFailed(code, problem);
  }

  void reset() {
    ++_generation;
    value = const JoinIdle();
  }

  bool _stale(int generation) => _disposed || generation != _generation;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
