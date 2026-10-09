import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'backdrop.dart';
import 'feedback.dart';
import 'navigation.dart';

/// How a pushed page is left: back (a step in a flow or a detail) or close
/// (a self-contained task such as a round or an editor).
enum AtchaPageExit { back, close }

/// The frame of every pushed page (settings, a game, an editor, a detail):
/// the wine backdrop, a transparent top bar with the exit in a glass
/// circle and optional actions, scrollable content in a reading column,
/// and an optional action area in the bottom thumb zone.
///
/// Tab roots (Bugün / Oyna / Biz) compose their own headers.
class AtchaPage extends StatelessWidget {
  const AtchaPage({
    super.key,
    this.children = const [],
    this.slivers,
    this.exit = AtchaPageExit.back,
    this.onExit,
    this.exitLabel,
    this.actions = const [],
    this.notice,
    this.bottom,
    this.onRefresh,
    this.title,
    this.backdrop,
    this.backdropTint,
    this.maxWidth = AtchaSpace.readable,
    this.padding = const EdgeInsets.fromLTRB(
      AtchaSpace.gutter,
      AtchaSpace.sm,
      AtchaSpace.gutter,
      AtchaSpace.x3l,
    ),
  });

  final List<Widget> children;

  /// Lazily built content instead of [children]: long, image-led pages
  /// (catalogs, galleries) pass slivers so only what nears the viewport is
  /// built. Kept to [maxWidth] and inset by [padding] like [children].
  final List<Widget>? slivers;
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

  /// A small centred title in the bar (the large title goes in [children]
  /// as an [AtchaPageTitle]).
  final String? title;

  /// Changes the mood of the page's backdrop (stage, premium). Null keeps
  /// the route's calm backdrop.
  final AtchaBackdropVariant? backdrop;

  /// Tints the backdrop's glow (a family world's ink).
  final Color? backdropTint;

  /// Width of the content column ([AtchaSpace.hub] for galleries).
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final lazy = slivers;
    Widget content = lazy != null
        ? CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: padding,
                sliver: SliverReadable(
                  maxWidth: maxWidth,
                  sliver: SliverMainAxisGroup(slivers: lazy),
                ),
              ),
            ],
          )
        : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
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
    Widget page = Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.md,
                AtchaSpace.xs,
                AtchaSpace.md,
                0,
              ),
              child: Row(
                children: [
                  AtchaBackButton(
                    close: exit == AtchaPageExit.close,
                    semanticLabel: exitLabel,
                    onPressed: onExit,
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: notice != null || title == null
                        ? _Notice(notice: notice)
                        : Semantics(
                            header: true,
                            child: Text(
                              title!,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.headline.copyWith(
                                color: context.colors.textPrimary,
                              ),
                            ),
                          ),
                  ),
                  if (actions.isEmpty && title != null)
                    const SizedBox(width: AtchaSpace.minTarget),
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
    if (backdrop != null || backdropTint != null) {
      page = AtchaBackdrop(
        variant: backdrop ?? AtchaBackdropVariant.calm,
        tint: backdropTint,
        child: page,
      );
    }
    return page;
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

/// The heading block of a pushed page: optional eyebrow, the title, an
/// optional lead paragraph.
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
          const SizedBox(height: AtchaSpace.sm + 2),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: type.title1.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (lead != null) ...[
          const SizedBox(height: AtchaSpace.sm + 2),
          Text(
            lead!,
            style: type.callout.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// A sliver kept to [maxWidth] and centred on wide windows (a tab root's
/// reading column, built lazily).
class SliverReadable extends StatelessWidget {
  const SliverReadable({
    super.key,
    required this.sliver,
    this.maxWidth = AtchaSpace.readable,
  });

  final Widget sliver;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final side = ((constraints.crossAxisExtent - maxWidth) / 2).clamp(
          0.0,
          double.infinity,
        );
        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: side),
          sliver: sliver,
        );
      },
    );
  }
}
