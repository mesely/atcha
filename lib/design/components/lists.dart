import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'cards.dart';
import 'feedback.dart';
import 'pressable.dart';
import 'selection.dart';
import 'surfaces.dart';

/// A grouped list on a quiet veil, rows separated by inset hairlines (the
/// settings pattern). Put [AtchaListTile]s and [AtchaSwitchTile]s in
/// [children]; the group handles their dividers and inset.
class AtchaListGroup extends StatelessWidget {
  const AtchaListGroup({super.key, required this.children, this.title});

  final List<Widget> children;

  /// A small heading above the group.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final group = Container(
      decoration: BoxDecoration(
        // A functional surface: a tonal block, no outline.
        borderRadius: AtchaRadius.mdAll,
        color: context.veil(context.onPaper ? 0.05 : 0.07),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.lg),
      child: _InGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++)
              _GroupRow(last: i == children.length - 1, child: children[i]),
          ],
        ),
      ),
    );
    if (title == null) return group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AtchaSpace.xs,
            bottom: AtchaSpace.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              title!,
              style: context.type.footnote.copyWith(
                color: context.inkTertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        group,
      ],
    );
  }
}

class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;

  @override
  bool updateShouldNotify(_InGroup oldWidget) => false;
}

class _GroupRow extends InheritedWidget {
  const _GroupRow({required this.last, required super.child});

  final bool last;

  static bool isLast(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupRow>()?.last ?? false;

  @override
  bool updateShouldNotify(_GroupRow oldWidget) => last != oldWidget.last;
}

/// A leading glyph in a small rounded tile (settings rows).
class _LeadingTile extends StatelessWidget {
  const _LeadingTile({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: AtchaRadius.xsAll,
      color: color.withValues(alpha: 0.12),
    ),
    child: Icon(icon, size: AtchaIcons.scaled(context, 18), color: color),
  );
}

/// Settings-style row. 56 dp minimum, hairline divider below by default
/// (inside an [AtchaListGroup] the group decides). Paper-aware.
class AtchaListTile extends StatelessWidget {
  const AtchaListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.onPressed,
    this.showChevron,
    this.divider = true,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? leading;
  final Widget? trailing;

  /// Current value shown at the trailing edge (e.g. a chosen language).
  final String? value;
  final VoidCallback? onPressed;

  /// Defaults to true when [onPressed] is set and [trailing] is null.
  final bool? showChevron;
  final bool divider;

  /// Terracotta title, for "delete account" style rows.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final chevron = showChevron ?? (onPressed != null && trailing == null);
    final danger = context.onPaper ? colors.roseDeep : colors.error;
    final titleColor = destructive ? danger : context.ink;
    final inGroup = _InGroup.of(context);
    final showDivider = inGroup ? !_GroupRow.isLast(context) : divider;

    Widget row(AtchaPressState? state) => AnimatedContainer(
      duration: context.motion.fast,
      constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
      decoration: BoxDecoration(
        color: state?.highlighted ?? false ? colors.pressOverlay : null,
        border: showDivider
            ? Border(bottom: BorderSide(color: context.hairline))
            : null,
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            _LeadingTile(
              icon: leading!,
              color: destructive ? danger : context.ink,
            ),
            const SizedBox(width: AtchaSpace.md + 2),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: type.body.copyWith(
                    color: titleColor,
                    fontWeight: destructive ? FontWeight.w500 : null,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    subtitle!,
                    style: type.subhead.copyWith(color: context.inkTertiary),
                  ),
                ],
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AtchaSpace.md),
            // A long value ("Системна за замовчуванням") wraps under itself
            // instead of pushing the row off the screen.
            Flexible(
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: type.subhead.copyWith(color: context.inkTertiary),
              ),
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(width: AtchaSpace.md),
            trailing!,
          ],
          if (chevron) ...[
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.scaled(context, 16),
              color: context.inkTertiary,
            ),
          ],
        ],
      ),
    );

    if (onPressed == null) return MergeSemantics(child: row(null));
    return AtchaPressable(
      onPressed: onPressed,
      scaleOnPress: false,
      borderRadius: BorderRadius.zero,
      builder: (context, state) => row(state),
    );
  }
}

/// List row with an [AtchaSwitch]. The whole row toggles.
class AtchaSwitchTile extends StatelessWidget {
  const AtchaSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.divider = true,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool divider;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final inGroup = _InGroup.of(context);
    final showDivider = inGroup ? !_GroupRow.isLast(context) : divider;
    return AtchaPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      toggled: value,
      selectionHaptic: true,
      scaleOnPress: false,
      borderRadius: BorderRadius.zero,
      semanticLabel: subtitle == null ? title : '$title. $subtitle',
      excludeChildSemantics: true,
      builder: (context, state) => Opacity(
        opacity: state.enabled ? 1 : 0.45,
        child: Container(
          constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(bottom: BorderSide(color: context.hairline))
                : null,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                _LeadingTile(icon: leading!, color: context.ink),
                const SizedBox(width: AtchaSpace.md + 2),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: type.body.copyWith(color: context.ink)),
                    if (subtitle != null) ...[
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        subtitle!,
                        style: type.subhead.copyWith(
                          color: context.inkTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AtchaSpace.lg),
              AtchaSwitch(value: value),
            ],
          ),
        ),
      ),
    );
  }
}

/// Photo tile for memories. Falls back to a quiet placeholder while
/// loading or when the image fails; [moreCount] overlays "+N".
class MediaTile extends StatelessWidget {
  const MediaTile({
    super.key,
    required this.semanticLabel,
    this.image,
    this.onPressed,
    this.moreCount,
    this.aspectRatio = 1,
    this.loading = false,
    this.borderRadius = AtchaRadius.mdAll,
  });

  final String semanticLabel;
  final ImageProvider? image;
  final VoidCallback? onPressed;
  final int? moreCount;
  final double aspectRatio;
  final bool loading;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.raisedGradient.colors,
        ),
      ),
      alignment: Alignment.center,
      child: moreCount == null
          ? Icon(
              AtchaIcons.image,
              size: AtchaIcons.size,
              color: colors.textTertiary,
            )
          : null,
    );

    Widget content;
    if (loading) {
      content = const Skeleton(
        child: SkeletonBox(height: double.infinity, radius: BorderRadius.zero),
      );
    } else if (image == null) {
      content = placeholder;
    } else {
      content = Image(
        image: image!,
        fit: BoxFit.cover,
        frameBuilder: (context, child, frame, sync) =>
            frame == null && !sync ? placeholder : child,
        errorBuilder: (_, _, _) => Container(
          color: colors.surfacePrimary,
          alignment: Alignment.center,
          child: Icon(
            AtchaIcons.imageMissing,
            size: AtchaIcons.size,
            color: colors.textTertiary,
          ),
        ),
      );
    }

    final more = moreCount;
    final tile = AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: colors.glassBorder),
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              content,
              if (more != null && more > 0)
                ColoredBox(
                  color: colors.photoScrim(0.55),
                  child: Center(
                    child: Text(
                      context.l10n.mediaTileMore(more),
                      style: context.type.title2.copyWith(
                        color: colors.onPhoto,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (onPressed == null) {
      return Semantics(
        image: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: tile,
      );
    }
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      borderRadius: borderRadius,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => tile,
    );
  }
}

/// A light typographic entry: a small object, a title, a full sentence,
/// a hairline between entries. No card. Use it for secondary invitations
/// below a screen's main act ("Biraz daha biz", "Beklerken").
class LinkEntry extends StatelessWidget {
  const LinkEntry({
    super.key,
    required this.title,
    required this.detail,
    required this.leading,
    required this.onPressed,
    this.badge,
    this.last = false,
  });

  final String title;
  final String detail;

  /// The small object on the leading edge (an `ArtObject`, about 52pt).
  final Widget leading;

  /// A champagne label beside the title, with a sparkle (e.g. "Atcha+").
  final String? badge;
  final VoidCallback onPressed;

  /// Draws the closing hairline under the last entry of a run.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?badge, detail].join('. '),
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.borderSubtle),
            bottom: last
                ? BorderSide(color: colors.borderSubtle)
                : BorderSide.none,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
        child: Row(
          children: [
            leading,
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AtchaSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (badge != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AtchaIcons.sparkle,
                              size: AtchaIcons.scaled(
                                context,
                                AtchaIcons.sizeSmall,
                              ),
                              color: colors.champagne,
                            ),
                            const SizedBox(width: AtchaSpace.xxs),
                            Text(
                              badge!,
                              style: type.caption.copyWith(
                                color: colors.champagne,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    detail,
                    style: type.subhead.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.chevron,
              color: colors.textTertiary,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            ),
          ],
        ),
      ),
    );
  }
}

/// The one list grammar for anything inbox-like (conversations, notices,
/// activity): a source visual on the left, the content in the middle, the
/// time at the true top right, the status or preview below.
///
/// Rows are flat on the canvas with a hairline between them; only a row that
/// needs you ([highlighted]) takes a tonal ground.
class InboxRow extends StatelessWidget {
  const InboxRow({
    super.key,
    required this.leading,
    required this.title,
    this.overline,
    this.overlineColor,
    this.time,
    this.preview,
    this.status,
    this.highlighted = false,
    this.emphasis = false,
    this.titleLines = 2,
    this.last = false,
    this.onPressed,
    this.semanticLabel,
  });

  /// How many lines the title may take.
  final int titleLines;

  /// The source: a picture or avatar, about 52 pt.
  final Widget leading;
  final String title;

  /// A small label above the title (the kind of thing).
  final String? overline;
  final Color? overlineColor;

  /// Top right: usually a `RelativeActivityLabel`.
  final Widget? time;

  /// A line under the title.
  final String? preview;

  /// Bottom right: faces, a count, a dot.
  final Widget? status;

  /// This row needs you: a rose tonal ground.
  final bool highlighted;

  /// Bolder type (unread or your turn).
  final bool emphasis;
  final bool last;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final tone = colors.hue(AtchaHue.talk);
    Widget row(bool pressed) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: context.motion.fast,
          padding: EdgeInsets.symmetric(
            horizontal: highlighted ? AtchaSpace.md : 0,
            vertical: AtchaSpace.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.mdAll,
            color: highlighted
                ? tone.tint.withValues(alpha: pressed ? 0.9 : 0.7)
                : (pressed ? context.veil(0.06) : null),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: overline == null
                              ? const SizedBox.shrink()
                              : Text(
                                  overline!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.caption.copyWith(
                                    color: overlineColor ?? tone.ink,
                                  ),
                                ),
                        ),
                        if (time != null) ...[
                          const SizedBox(width: AtchaSpace.sm),
                          time!,
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: titleLines,
                      overflow: TextOverflow.ellipsis,
                      style: (emphasis ? type.title3 : type.headline).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (preview != null || status != null) ...[
                      const SizedBox(height: AtchaSpace.xs),
                      Row(
                        children: [
                          Expanded(
                            child: preview == null
                                ? const SizedBox.shrink()
                                : Text(
                                    preview!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: type.footnote.copyWith(
                                      fontWeight: emphasis
                                          ? FontWeight.w600
                                          : null,
                                      color: emphasis
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                                  ),
                          ),
                          if (status != null) ...[
                            const SizedBox(width: AtchaSpace.sm),
                            status!,
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!last && !highlighted) const CanvasRule(indent: 64),
        if (highlighted) const SizedBox(height: AtchaSpace.xs),
      ],
    );
    if (onPressed == null) return row(false);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      builder: (context, state) => row(state.highlighted),
    );
  }
}
