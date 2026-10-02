import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../data/push_service.dart';
import 'push_coordinator.dart';

/// Preference key: the one-time notification ask has been shown.
const pushPromptShownKey = 'push.prompt_shown';

/// Asks once whether to turn notifications on, the first time Today shows
/// a revealed day: the value is obvious by then (synthesis §6). Never
/// before, never during the reveal, never twice; the system prompt only
/// follows a yes here.
class PushPromptOnFirstReveal extends ConsumerStatefulWidget {
  const PushPromptOnFirstReveal({super.key, required this.revealed});

  final bool revealed;

  @override
  ConsumerState<PushPromptOnFirstReveal> createState() =>
      _PushPromptOnFirstRevealState();
}

class _PushPromptOnFirstRevealState
    extends ConsumerState<PushPromptOnFirstReveal> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    if (widget.revealed && !_checked) {
      _checked = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_maybeAsk()),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _maybeAsk() async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs.getBool(pushPromptShownKey) ?? false) return;
    final permission = await ref.read(pushServiceProvider).permission();
    if (permission != PushPermission.notDetermined || !mounted) return;
    await prefs.setBool(pushPromptShownKey, true);
    if (!mounted) return;
    final allow = await showAtchaBottomSheet<bool>(
      context,
      builder: (sheet) => const _PushAsk(),
    );
    if (allow == true) {
      await ref.read(pushCoordinatorProvider).requestAndRegister();
    }
  }
}

/// The ask itself: a love letter arriving, one line of why, one choice.
class _PushAsk extends StatelessWidget {
  const _PushAsk();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AtchaLottie(AtchaAnimation.loveLetter, size: 84))
              .atchaPop(),
          const SizedBox(height: AtchaSpace.lg),
          Center(child: Eyebrow(l10n.pushPromptEyebrow, color: colors.rose)),
          const SizedBox(height: AtchaSpace.sm),
          Semantics(
            header: true,
            child: Text(
              l10n.pushPromptTitle,
              textAlign: TextAlign.center,
              style: type.title2.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.pushPromptBody,
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.primary(
            label: l10n.pushPromptAllow,
            icon: AtchaIcons.notifications,
            haptic: AtchaHaptic.light,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AtchaSpace.xs),
          AtchaButton.tertiary(
            label: l10n.pushPromptLater,
            expand: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
