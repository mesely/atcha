import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/supabase/failure.dart';
import '../design/design.dart';
import '../features/session/presentation/session_controller.dart';

/// Shown while the first session snapshot loads. Quiet by design: just the
/// wordmark. If the very first load fails (offline, no cache), offers retry.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final failed = session.hasError && !session.hasValue;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AtchaSpace.gutter),
          child: Center(
            child: failed
                ? ErrorState(
                    message: mapError(session.error!).message(context.l10n),
                    onRetry: () => ref.invalidate(sessionProvider),
                  )
                : Semantics(
                    label: context.l10n.commonLoading,
                    child: Text(
                      context.l10n.appName,
                      style: context.type.headline.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
