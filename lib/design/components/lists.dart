import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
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
    final colors = context.colors;
    final group = Container(
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: context.veil(context.onPaper ? 0.04 : 0.055),
        border: Border.all(
          color: context.onPaper ? colors.paperBorder : colors.glassBorder,
        ),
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
