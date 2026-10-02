import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'feedback.dart';
import 'navigation.dart';

/// How a pushed page is left: back (a step in a flow or a detail) or close
/// (a self-contained task such as a round or an editor).
enum AtchaPageExit { back, close }

/// The frame of every pushed page (settings, a game, an editor, a detail):
/// a top bar with the exit and optional actions, scrollable content at a
/// readable measure, and an optional action area in the bottom thumb zone.
/// Tab roots (Bugün / Oyna / Biz) have their own headers.
class AtchaPage extends StatelessWidget {
  const AtchaPage({
    super.key,
    required this.children,
    this.exit = AtchaPageExit.back,
    this.onExit,
    this.exitLabel,
    this.actions = const [],
    this.notice,
    this.bottom,
    this.onRefresh,
    this.padding = const EdgeInsets.fromLTRB(
      AtchaSpace.gutter,
      AtchaSpace.lg,
      AtchaSpace.gutter,
      AtchaSpace.x3l,
    ),
  });

  final List<Widget> children;
  final AtchaPageExit exit;

  /// Defaults to popping the route.
  final VoidCallback? onExit;

  /// Overrides the exit's accessibility label ("Geri" / "Kapat").
  final String? exitLabel;

  /// Icon buttons at the trailing edge of the bar.
  final List<Widget> actions;

  /// One quiet live-region line in the bar (a failure in words).
  final String? notice;

  /// Pinned under the content: the primary action, in thumb reach.
  final Widget? bottom;

  /// Pull to refresh.
  final Future<void> Function()? onRefresh;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
    if (onRefresh != null) {
      content = AtchaRefresh(onRefresh: onRefresh!, child: content);
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.lg,
                AtchaSpace.sm,
                AtchaSpace.lg,
                0,
              ),
              child: Row(
                children: [
                  AtchaIconButton(
                    icon: exit == AtchaPageExit.back
                        ? AtchaIcons.back
                        : AtchaIcons.close,
                    semanticLabel:
                        exitLabel ??
                        (exit == AtchaPageExit.back
                            ? l10n.commonBack
                            : l10n.commonClose),
                    onPressed: onExit ?? () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(child: _Notice(notice: notice)),
                  ...actions,
                ],
              ),
            ),
            Expanded(child: content),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.gutter,
                  AtchaSpace.md,
                  AtchaSpace.gutter,
                  AtchaSpace.lg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AtchaSpace.readable,
                    ),
                    child: bottom,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({this.notice});

  final String? notice;

  @override
  Widget build(BuildContext context) {
    final text = notice;
    return AnimatedSwitcher(
      duration: context.motion.base,
      child: text == null
          ? const SizedBox.shrink()
          : Semantics(
              key: ValueKey(text),
              liveRegion: true,
              child: Row(
                children: [
                  Icon(
                    AtchaIcons.failed,
                    size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                    color: context.colors.textSecondary,
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Flexible(
                    child: Text(
                      text,
                      style: context.type.caption.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The heading block of a pushed page: optional eyebrow, the serif title,
/// an optional lead paragraph.
class AtchaPageTitle extends StatelessWidget {
  const AtchaPageTitle({
    super.key,
    required this.title,
    this.eyebrow,
    this.lead,
  });

  final String title;

  /// A ready widget (usually an `Eyebrow`).
  final Widget? eyebrow;
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          eyebrow!,
          const SizedBox(height: AtchaSpace.md),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: type.headline.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (lead != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(lead!, style: type.body.copyWith(color: colors.textSecondary)),
        ],
      ],
    );
  }
}
