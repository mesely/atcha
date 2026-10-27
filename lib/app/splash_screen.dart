import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/supabase/failure.dart';
import '../design/design.dart';
import '../features/session/presentation/session_controller.dart';

/// Shown while the first session snapshot loads. Quiet by design: the two of
/// them and the wordmark on the canvas. If the very first load fails
/// (offline, no cache), says so and offers retry.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final failed = session.hasError && !session.hasValue;
    final at = context.at;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: failed
                ? _SplashFailure(
                    message: mapError(session.error!).message(context.l10n),
                    onRetry: () => ref.invalidate(sessionProvider),
                  )
                : Semantics(
                    label: context.l10n.commonLoading,
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _SplashPair(),
                          const SizedBox(height: 20),
                          Text(
                            context.l10n.appName,
                            style: AtType.h2.copyWith(color: at.ivory),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// The two of them, round and overlapping, drawn as plain images so they are
/// there on the very first frame.
class _SplashPair extends StatelessWidget {
  const _SplashPair();

  static const double size = 52;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    Widget disc(String who) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.felt,
        border: Border.all(color: at.wine1, width: 2),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/atcha/cast/avatar_$who.webp',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    );
    return SizedBox(
      width: size * 2 - 10,
      height: size,
      child: Stack(
        children: [
          Positioned(left: 0, child: disc('hilo')),
          Positioned(left: size - 10, child: disc('selo')),
        ],
      ),
    );
  }
}

/// The first load did not work: one calm sentence and the way to try again.
class _SplashFailure extends StatelessWidget {
  const _SplashFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AtObject('mend', AtHue.sage, size: 72),
            const SizedBox(height: 20),
            Text(
              context.l10n.errorTitle,
              textAlign: TextAlign.center,
              style: AtType.h3.copyWith(color: at.ivory),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
            const SizedBox(height: 24),
            AtButton(
              kind: AtButtonKind.canvas,
              label: context.l10n.commonRetry,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
