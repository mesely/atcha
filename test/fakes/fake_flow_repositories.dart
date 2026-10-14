import 'dart:async';
import 'dart:ui';

import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/auth/data/auth_repository.dart';
import 'package:atcha/features/couple/data/couple_repository.dart';
import 'package:atcha/features/couple/data/invite_sharer.dart';
import 'package:atcha/features/couple/domain/invite.dart';
import 'package:atcha/features/onboarding/data/onboarding_repository.dart';
import 'package:atcha/features/safety/legal_acceptance.dart';

/// In-memory [AuthRepository]. [validCode] verifies; anything else fails
/// like GoTrue does for a wrong code.
class FakeAuthRepository implements AuthRepository {
  final sentTo = <String>[];
  final verifyAttempts = <String>[];
  final socialAttempts = <SocialProvider>[];
  String validCode = '123456';

  /// Thrown by the next [sendEmailCode] (then cleared).
  AppFailure? sendFailure;

  /// Holds [sendEmailCode] open until completed (loading states).
  Completer<void>? sendGate;
  Completer<void>? verifyGate;

  /// Called when a code verifies (e.g. to sign the fake session in).
  void Function()? onVerified;

  @override
  Future<void> sendEmailCode(String email) async {
    sentTo.add(email);
    if (sendGate != null) await sendGate!.future;
    final failure = sendFailure;
    sendFailure = null;
    if (failure != null) throw failure;
  }

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    verifyAttempts.add(code);
    if (verifyGate != null) await verifyGate!.future;
    if (code != validCode) {
      throw const AuthFailure(AuthFailureKind.invalidCredentials);
    }
    onVerified?.call();
  }

  @override
  Future<void> signInWith(SocialProvider provider) async {
    socialAttempts.add(provider);
  }

  /// (email, passphrase) pairs tried through the review sign-in.
  final reviewAttempts = <(String, String)>[];
  String reviewPassphrase = 'right';

  @override
  Future<void> reviewSignIn({
    required String email,
    required String passphrase,
  }) async {
    reviewAttempts.add((email, passphrase));
    if (passphrase != reviewPassphrase) {
      throw const AuthFailure(AuthFailureKind.invalidCredentials);
    }
    onVerified?.call();
  }

  /// Emails signed in through the dev shortcut.
  final devSignIns = <String>[];

  @override
  Future<void> devSignIn(String email) async {
    devSignIns.add(email);
    onVerified?.call();
  }
}

/// In-memory [CoupleRepository] with scriptable outcomes.
class FakeCoupleRepository implements CoupleRepository {
  FakeCoupleRepository({DateTime? now})
    : _now = now ?? DateTime(2026, 10, 1, 10);

  final DateTime _now;
  final codes = ['K7QM2XAB', 'R4TW9HNC', 'P8DZ3MEV'];
  int created = 0;
  int cancelled = 0;
  final previewed = <String>[];
  final accepted = <String>[];

  /// Inviter names by code; unknown codes fail as `invite_invalid`.
  final invites = <String, String>{'H3LALX9Q': 'Hilal'};

  /// Forces the next preview / accept to fail with this.
  AppFailure? previewFailure;
  AppFailure? acceptFailure;
  AppFailure? createFailure;
  bool restored = false;

  Completer<void>? createGate;
  Completer<void>? previewGate;
  Completer<void>? acceptGate;

  @override
  Future<InviteCode> createInvite() async {
    if (createGate != null) await createGate!.future;
    if (createFailure != null) throw createFailure!;
    final code = codes[created % codes.length];
    created++;
    return InviteCode(code: code, expiresAt: _now.add(const Duration(days: 7)));
  }

  @override
  Future<void> cancelInvite() async => cancelled++;

  @override
  Future<InvitePreview> previewInvite(String code) async {
    previewed.add(code);
    if (previewGate != null) await previewGate!.future;
    if (previewFailure != null) throw previewFailure!;
    final name = invites[code];
    if (name == null) throw const BackendFailure(BackendCode.inviteInvalid);
    return InvitePreview(
      inviterName: name,
      expiresAt: _now.add(const Duration(days: 6)),
    );
  }

  /// Runs after a successful accept, like the server linking the couple
  /// (tests point the session at the joined couple here).
  void Function()? onAccepted;

  @override
  Future<JoinResult> acceptInvite(String code) async {
    accepted.add(code);
    if (acceptGate != null) await acceptGate!.future;
    if (acceptFailure != null) throw acceptFailure!;
    onAccepted?.call();
    return JoinResult(coupleId: 'c-joined', restored: restored);
  }
}

class FakeOnboardingRepository implements OnboardingRepository {
  final savedNames = <String>[];
  bool failSave = false;

  @override
  Future<void> saveDisplayName(String name) async {
    savedNames.add(name);
    if (failSave) throw const OfflineFailure();
  }

  /// `save_onboarding_couple` calls: (start, long distance).
  final savedCouples = <(DateTime?, bool?)>[];

  @override
  Future<void> saveCouple({
    DateTime? relationshipStart,
    bool? longDistance,
    String? timezone,
  }) async {
    savedCouples.add((relationshipStart, longDistance));
    if (failSave) throw const OfflineFailure();
  }

  @override
  Future<String?> deviceTimezone() async => 'Europe/Istanbul';
}

class FakeInviteSharer implements InviteSharer {
  final shared = <String>[];
  final copied = <String>[];
  bool userPicksTarget = true;

  @override
  Future<bool> share({
    required String text,
    required String subject,
    Rect? origin,
  }) async {
    shared.add(text);
    return userPicksTarget;
  }

  @override
  Future<void> copy(String text) async => copied.add(text);
}

class FakeAnalytics implements Analytics {
  final events = <(AnalyticsEvent, Map<AnalyticsProp, Object?>)>[];

  Iterable<AnalyticsEvent> get names => events.map((e) => e.$1);

  @override
  Future<void> track(
    AnalyticsEvent event, {
    Map<AnalyticsProp, Object?> props = const {},
  }) async => events.add((event, props));
}

/// Legal acceptance; already accepted unless a test asks for the sheet.
class FakeLegalAcceptanceRepository implements LegalAcceptanceRepository {
  bool accepted = true;
  final acceptedVersions = <String>[];

  @override
  Future<bool> hasAccepted(String version) async => accepted;

  @override
  Future<void> accept(String version) async {
    acceptedVersions.add(version);
    accepted = true;
  }
}
