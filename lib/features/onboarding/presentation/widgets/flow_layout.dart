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
  });

  final Widget? topBar;
  final List<Widget> children;

  /// Bottom actions, primary first.
  final List<Widget> actions;

  /// Centre the content vertically (moments); otherwise it starts at the
  /// top like a page.
  final bool centered;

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
                      constraints: const BoxConstraints(
                        maxWidth: AtchaSpace.readable,
                      ),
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
  const _Readable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
      child: child,
    ),
  );
}

/// Keeps the theme's outline borders out of fields that draw their own
/// shell. `AtchaTextField` uses a collapsed decoration, which still inherits
/// the theme's `focusedBorder`, so a second outline would appear inside the
/// shell on focus. Wrap such fields in this.
class PlainFieldTheme extends StatelessWidget {
  const PlainFieldTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
      ),
      child: child,
    );
  }
}

/// Serif title and one supporting paragraph: the head of a flow step.
class FlowHeader extends StatelessWidget {
  const FlowHeader({super.key, required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: type.headline.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(body!, style: type.body.copyWith(color: colors.textSecondary)),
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
    semanticLabel: context.l10n.onboardingBack,
    onPressed: onPressed,
  );
}

/// An error under a field: icon and text (never color alone), announced as
/// a live region.
class FieldMessage extends StatelessWidget {
  const FieldMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // Optically centres the icon on the first line of text.
            padding: const EdgeInsets.only(top: AtchaSpace.xs / 2),
            child: Icon(
              AtchaIcons.failed,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.error,
            ),
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Text(
              message,
              style: context.type.bodySmall.copyWith(color: colors.error),
            ),
          ),
        ],
      ),
    );
  }
}
