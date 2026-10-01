import 'package:flutter/foundation.dart';

import '../../../app/deep_links.dart';
import '../../../core/supabase/failure.dart';

/// Invite codes are 8 characters from an unambiguous alphabet
/// (`generate_invite_code` in the core migration).
const inviteCodeLength = 8;

/// Turns whatever the user typed or pasted into the form the server
/// expects: a pasted invite link becomes its code; spaces, dashes and other
/// separators go; letters are uppercased. Validity is the server's call.
String normalizeInviteCode(String input) {
  final trimmed = input.trim();
  final fromLink = trimmed.contains('/')
      ? inviteCodeFromUri(Uri.tryParse(trimmed) ?? Uri())
      : null;
  // ASCII uppercasing on purpose: codes are Latin; a Turkish keyboard's
  // `i` must become `I`, not `İ`.
  return (fromLink ?? trimmed).toUpperCase().replaceAll(
    RegExp('[^A-Z0-9]'),
    '',
  );
}

/// The code alphabet (`generate_invite_code`): no 0/O and no 1/I, so a code
/// read aloud or copied by hand can't be mistaken for another.
const inviteCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Characters left over after [normalizeInviteCode] that no code can
/// contain (only `0`, `1`, `O` and `I` remain possible), in typing order.
List<String> inviteCodeForbiddenChars(String normalized) => [
  for (final c in normalized.split(''))
    if (!inviteCodeAlphabet.contains(c)) c,
];

/// Whether [normalized] could be a code at all: the right length and only
/// alphabet characters. Checked before calling the server, so a typo gets an
/// instant explanation and never counts toward the server's rate limit
/// (which counts malformed codes like any other failed attempt).
bool isWellFormedInviteCode(String normalized) =>
    normalized.length == inviteCodeLength &&
    inviteCodeForbiddenChars(normalized).isEmpty;

/// `K7QM2XAB` → `K7QM 2XAB`: two groups of four are easier to read aloud.
String formatInviteCode(String code) {
  const half = inviteCodeLength ~/ 2;
  if (code.length <= half) return code;
  return '${code.substring(0, half)} ${code.substring(half)}';
}

/// One character at a time, so screen readers spell the code.
String spellInviteCode(String code) => code.split('').join(' ');

/// The universal link a partner opens: `https://atcha.app/i/<code>`.
Uri inviteLink(String code) =>
    Uri(scheme: 'https', host: 'atcha.app', pathSegments: ['i', code]);

@immutable
class InviteCode {
  const InviteCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;
}

/// What the joining partner sees before accepting: whose invite this is.
@immutable
class InvitePreview {
  const InvitePreview({required this.inviterName, required this.expiresAt});

  final String inviterName;
  final DateTime? expiresAt;

  /// First word of the inviter's name, as copy uses it.
  String get inviterFirstName {
    final trimmed = inviterName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }
}

@immutable
class JoinResult {
  const JoinResult({required this.coupleId, required this.restored});

  final String coupleId;

  /// The same two people re-linked within 30 days and got their old space
  /// back.
  final bool restored;
}

/// Every way joining can fail, as the UI explains it. Each has exactly one
/// way forward.
enum JoinProblem {
  /// Unknown, cancelled, superseded or already used.
  invalid,

  /// Not a code at all (wrong length, or 0/O/1/I, which codes never
  /// contain). Detected on the device; the server is never asked.
  malformed,
  expired,

  /// The user's own code.
  own,

  /// The user is already in an active couple.
  alreadyConnected,

  /// The inviter's couple can't take a partner any more.
  unavailable,
  rateLimited,
  offline,
  unknown;

  static JoinProblem fromFailure(AppFailure failure) => switch (failure) {
    BackendFailure(code: BackendCode.inviteInvalid) => invalid,
    BackendFailure(code: BackendCode.inviteExpired) => expired,
    BackendFailure(code: BackendCode.inviteOwn) => own,
    BackendFailure(code: BackendCode.alreadyConnected) => alreadyConnected,
    BackendFailure(code: BackendCode.inviteUnavailable) => unavailable,
    BackendFailure(code: BackendCode.rateLimited) => rateLimited,
    OfflineFailure() || TimeoutFailure() => offline,
    _ => unknown,
  };

  /// The code itself is unusable: the pending deep-link code can be
  /// forgotten.
  bool get isTerminal => switch (this) {
    invalid ||
    malformed ||
    expired ||
    own ||
    alreadyConnected ||
    unavailable => true,
    rateLimited || offline || unknown => false,
  };

  /// Worth repeating the same request.
  bool get isRetryable => this == offline || this == unknown;
}
