import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';
import '../../couple/presentation/widgets/fade_up.dart';
import '../../couple/presentation/widgets/pair_mark.dart';
import '../../onboarding/data/onboarding_draft.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';

/// The brand moment: two circles meet and overlap, then one serif line.
/// No carousel, no social proof, two ways in.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  /// Length of the opening sequence.
  static const sequence = Duration(milliseconds: 1600);

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: WelcomeScreen.sequence,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduced) {
      _c.value = 1;
    } else if (_c.isDismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _start({required bool haveCode}) async {
    await ref
        .read(onboardingStoreProvider)
        .setConnectIntent(haveCode ? ConnectMode.enter : null);
    if (mounted) await context.push(Routes.auth);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final motion = context.motion;

    final meet = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.05, 0.6, curve: AtchaMotion.emphasized),
    );
    final title = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.45, 0.8, curve: AtchaMotion.emphasized),
    );
    final line = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.6, 0.95, curve: AtchaMotion.emphasized),
    );

    return Scaffold(
      body: FlowLayout(
        centered: true,
        actions: [
          AtchaButton.primary(
            label: l10n.welcomeStart,
            onPressed: () => _start(haveCode: false),
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.welcomeHaveCode,
            expand: true,
            onPressed: () => _start(haveCode: true),
          ),
        ],
        children: [
          Center(
            child: AnimatedBuilder(
              animation: meet,
              builder: (context, _) => PairMark(together: meet.value),
            ),
          ),
          const SizedBox(height: AtchaSpace.xl),
          FadeUp(
            animation: title,
            distance: 0,
            child: Center(
              child: Eyebrow(l10n.appName, color: colors.textSecondary),
            ),
          ),
          const SizedBox(height: AtchaSpace.x2l),
          FadeUp(
            animation: title,
            distance: motion.fadeUpDistance,
            child: Semantics(
              header: true,
              child: Text(
                l10n.welcomeTitle,
                textAlign: TextAlign.center,
                textScaler: AtchaType.displayScaler(context),
                style: type.display.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          FadeUp(
            animation: line,
            distance: motion.fadeUpDistance,
            child: Center(
              child: ConstrainedBox(
                // A short measure so each sentence sits on its own line.
                constraints: const BoxConstraints(maxWidth: AtchaSpace.x4l * 5),
                child: Text(
                  l10n.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: type.body.copyWith(color: colors.textSecondary),
                ),
              ),
            ),
          ),
          // Lifts the group to the optical centre, above the true middle.
          const SizedBox(height: AtchaSpace.x3l),
        ],
      ),
    );
  }
}
