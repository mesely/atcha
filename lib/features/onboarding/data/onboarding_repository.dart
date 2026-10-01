import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';

/// The small writes onboarding makes before `complete_onboarding`.
abstract interface class OnboardingRepository {
  /// Saves the first name right away, so a partner previewing this user's
  /// invite already sees it.
  Future<void> saveDisplayName(String name);

  /// The device's IANA timezone (`Europe/Istanbul`), or null when the
  /// platform won't say. The daily question arrives at 09:00 in it.
  Future<String?> deviceTimezone();
}

class SupabaseOnboardingRepository implements OnboardingRepository {
  SupabaseOnboardingRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> saveDisplayName(String name) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw const AuthFailure(AuthFailureKind.sessionExpired);
    }
    try {
      // `display_name` is one of the column-granted fields of `profiles`;
      // RLS limits the update to the caller's own row.
      await _client
          .from('profiles')
          .update({'display_name': name})
          .eq('id', uid);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<String?> deviceTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      return info.identifier.isEmpty ? null : info.identifier;
    } on Object {
      return null;
    }
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => SupabaseOnboardingRepository(ref.watch(supabaseClientProvider)),
);
