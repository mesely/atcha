// ═════════════════════════════════════════════════════════════════════════
// DEV ONLY: instant sign-in for the two seeded local test accounts.
//
// Never reachable in a shipped app. Three independent locks, all required:
//
//   1. kDebugMode: a compile-time constant that is false in profile and
//      release builds, so every branch guarded by it is tree-shaken away
//      from store and web release builds.
//   2. A local backend: SUPABASE_URL must point at this machine (127.0.0.1,
//      localhost, ::1, *.localhost) or the Android emulator's host alias
//      (10.0.2.2). A debug build pointed at a hosted project never offers it.
//   3. The password below exists only on the two accounts that
//      tool/local_stack/seed_dev_couple.mjs creates on the local stack.
//      Hosted accounts are passwordless (email code), so it opens nothing
//      there even if the first two locks were removed.
//
// Setup and usage: docs/dev-test-couple.md.
// ═════════════════════════════════════════════════════════════════════════
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/env.dart';

/// A seeded local test account.
@immutable
class DevAccount {
  const DevAccount({required this.email, required this.name});

  final String email;
  final String name;
}

abstract final class DevSignIn {
  /// The seeded couple (tool/local_stack/seed_dev_couple.mjs).
  static const accounts = [
    DevAccount(email: 'slmnylmz2002@gmail.com', name: 'Selman'),
    DevAccount(email: 'hilalsayarr5@gmail.com', name: 'Hilal'),
  ];

  /// Set on those accounts by the local seed only. Not a secret: it is
  /// meaningless anywhere but the local stack (see lock 3 above).
  static const localPassword = 'atcha-local-dev-couple-only';

  /// Lock 1 + lock 2 for this build.
  static bool get enabled => kDebugMode && isLocalBackend(Env.supabaseUrl);

  /// Lock 2: the backend runs on this machine (or the emulator's host).
  static bool isLocalBackend(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    return host == '127.0.0.1' ||
        host == 'localhost' ||
        host == '::1' ||
        host == '[::1]' ||
        host == '10.0.2.2' ||
        host.endsWith('.localhost');
  }

  /// The seeded account for [email], if any.
  static DevAccount? accountFor(String email) {
    final e = email.trim().toLowerCase();
    for (final a in accounts) {
      if (a.email == e) return a;
    }
    return null;
  }
}

/// Whether this build offers the dev sign-in (tests override it).
final devSignInEnabledProvider = Provider<bool>((ref) => DevSignIn.enabled);
