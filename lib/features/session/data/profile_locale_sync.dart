import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_locale.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../presentation/session_controller.dart';

/// Keeps `profiles.locale` equal to the language this person uses, so the
/// server picks content their language can show and writes their pushes in
/// it. Best effort: a failed write is retried on the next change or launch.
final profileLocaleSyncProvider = Provider<void>((ref) {
  final userId = ref.watch(authUserIdProvider).value;
  final language = ref.watch(contentLanguageProvider);
  if (userId == null) return;
  unawaited(() async {
    try {
      await ref
          .read(supabaseClientProvider)
          .from('profiles')
          .update({'locale': language})
          .eq('id', userId);
    } on Object {
      // Offline or no backend (tests): the next launch tries again.
    }
  }());
});
