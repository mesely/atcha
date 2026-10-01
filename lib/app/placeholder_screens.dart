import 'package:flutter/material.dart';

import '../design/design.dart';

/// Stand-ins for the feature screens. Each feature replaces its route's
/// builder in `router.dart` with the real screen.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    this.showBack = false,
  });

  final String title;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AtchaSpace.sm),
              SizedBox(
                height: AtchaSpace.minTarget,
                child: showBack
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AtchaIconButton(
                          icon: AtchaIcons.back,
                          semanticLabel: l10n.commonClose,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: AtchaSpace.lg),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.type.headline.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                l10n.placeholderBody,
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// First screen for signed-out users: one serif line, two actions.
class WelcomePlaceholder extends StatelessWidget {
  const WelcomePlaceholder({
    super.key,
    required this.onStart,
    required this.onHaveCode,
  });

  final VoidCallback onStart;
  final VoidCallback onHaveCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.gutter,
            AtchaSpace.x3l,
            AtchaSpace.gutter,
            AtchaSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.appName,
                style: context.type.eyebrow.copyWith(
                  color: context.colors.textTertiary,
                ),
              ),
              const Spacer(),
              Text(
                l10n.welcomeTitle,
                style: context.type.display.copyWith(
                  color: context.colors.textPrimary,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
              const SizedBox(height: AtchaSpace.x3l),
              AtchaButton.primary(label: l10n.welcomeStart, onPressed: onStart),
              const SizedBox(height: AtchaSpace.md),
              AtchaButton.secondary(
                label: l10n.welcomeHaveCode,
                onPressed: onHaveCode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
