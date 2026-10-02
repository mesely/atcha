import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The frame every entry-flow screen shares (sign-in, code, onboarding,
/// connect, join): an optional 48 dp top bar, scrolling content within the
/// readable measure, and the actions pinned to the bottom thumb zone, above
/// the keyboard when it is open.
class FlowLayout extends StatelessWidget {
  const FlowLayout({
    super.key,
    required this.children,
    this.topBar,
    this.actions = const [],
    this.centered = false,
    this.maxWidth = AtchaSpace.readable,
  });

  final Widget? topBar;
  final List<Widget> children;

  /// Bottom actions, primary first.
  final List<Widget> actions;

  /// Centre the content vertically (moments); otherwise it starts at the
  /// top like a page.
  final bool centered;

  /// Width of the content column on wide screens.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          if (topBar != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.md,
                AtchaSpace.sm,
                AtchaSpace.gutter,
                0,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AtchaSpace.minTarget,
                ),
                child: topBar,
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AtchaSpace.gutter,
                  vertical: AtchaSpace.xl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - AtchaSpace.xl * 2)
                        .clamp(0, double.infinity),
                  ),
                  child: Align(
                    alignment: centered
                        ? Alignment.center
                        : Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.gutter,
                AtchaSpace.sm,
                AtchaSpace.gutter,
                AtchaSpace.lg,
              ),
              child: _Readable(
                maxWidth: maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: actions,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Readable extends StatelessWidget {
  const _Readable({required this.child, required this.maxWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// The head of a flow step: an optional piece of art, a confident title and
/// one supporting paragraph.
///
/// [moment] sets the title in the expressive serif, kept for the few lines
/// that carry the story (the welcome pages, an invitation).
class FlowHeader extends StatelessWidget {
  const FlowHeader({
    super.key,
    required this.title,
    this.body,
    this.art,
    this.centered = false,
    this.moment = false,
  });

  final String title;
  final String? body;

  /// Sits above the title (an [ArtObject], a scene, the pair mark).
  final Widget? art;
  final bool centered;
  final bool moment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (art != null) ...[art!, const SizedBox(height: AtchaSpace.xl)],
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: align,
            style: (moment ? type.moment : type.title1).copyWith(
              color: colors.textPrimary,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(
            body!,
            textAlign: align,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// Back arrow for a flow's top bar.
class FlowBackButton extends StatelessWidget {
  const FlowBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AtchaIconButton(
    icon: AtchaIcons.back,
    style: AtchaIconButtonStyle.glass,
    semanticLabel: context.l10n.onboardingBack,
    onPressed: onPressed,
  );
}

/// How a [FieldMessage] or [FlowNotice] reads.
enum FlowTone {
  /// Something went wrong and needs the user: terracotta, never alarming.
  error,

  /// A friendly explanation (your own code, a hint): ivory, no alarm.
  info,

  /// Good news (a code was sent again): sage.
  success,
}

/// One line under a field: icon and text (never color alone), announced as
/// a live region. [FlowTone.error] by default.
class FieldMessage extends StatelessWidget {
  const FieldMessage(this.message, {super.key, this.tone = FlowTone.error});

  final String message;
  final FlowTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, color) = _toneStyle(context, tone);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // Optically centres the icon on the first line of text.
            padding: const EdgeInsets.only(top: AtchaSpace.xxs),
            child: Icon(
              icon,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: color,
            ),
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Text(
              message,
              style: context.type.subhead.copyWith(
                color: tone == FlowTone.info ? colors.textSecondary : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

(IconData, Color) _toneStyle(BuildContext context, FlowTone tone) {
  final colors = context.colors;
  return switch (tone) {
    FlowTone.error => (AtchaIcons.failed, colors.terracotta),
    FlowTone.info => (AtchaIcons.us, colors.rose),
    FlowTone.success => (AtchaIcons.success, colors.sage),
  };
}

/// A soft glass note for something the flow wants to say at more length:
/// a server refusal, your own invite code. Optional [title] in medium
/// weight, an [action] under the text. Announced as a live region.
class FlowNotice extends StatelessWidget {
  const FlowNotice({
    super.key,
    required this.message,
    this.title,
    this.tone = FlowTone.error,
    this.action,
  });

  final String? title;
  final String message;
  final FlowTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final (icon, color) = _toneStyle(context, tone);
    return Semantics(
      liveRegion: true,
      container: true,
      child: GlassSurface(
        tint: color.withValues(alpha: tone == FlowTone.info ? 0.08 : 0.1),
        borderRadius: AtchaRadius.mdAll,
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.lg,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xxs),
              child: Icon(
                icon,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: color,
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: type.subhead.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.xxs),
                  ],
                  Text(
                    message,
                    style: type.subhead.copyWith(color: colors.textSecondary),
                  ),
                  if (action != null) ...[
                    const SizedBox(height: AtchaSpace.sm),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft radial light placed behind a hero (art, the pair mark), so the
/// focal point of an entry screen glows out of the wine.
class FlowGlow extends StatelessWidget {
  const FlowGlow({
    super.key,
    required this.child,
    this.color,
    this.radius = 0.62,
    this.strength = 0.28,
  });

  final Widget child;
  final Color? color;

  /// Of the child's shortest side.
  final double radius;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final glow = color ?? context.colors.rose;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: radius,
          colors: [
            glow.withValues(alpha: strength),
            glow.withValues(alpha: 0),
          ],
        ),
      ),
      child: child,
    );
  }
}
