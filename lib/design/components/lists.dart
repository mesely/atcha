import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'feedback.dart';
import 'pressable.dart';
import 'selection.dart';

/// Section head: sans title, optional quiet trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: type.title.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          AtchaPressable(
            onPressed: onAction,
            semanticLabel: actionLabel,
            excludeChildSemantics: true,
            borderRadius: AtchaRadius.smAll,
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
              child: Center(
                widthFactor: 1,
                child: Text(
                  actionLabel!,
                  style: type.bodySmall.copyWith(
                    color: state.highlighted
                        ? colors.textPrimary
                        : colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Settings-style row. 56 dp minimum, hairline divider below by default.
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

  /// Error-colored title, for "delete account" style rows.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final chevron = showChevron ?? (onPressed != null && trailing == null);
    final titleColor = destructive ? colors.error : colors.textPrimary;

    Widget row(AtchaPressState? state) => AnimatedContainer(
      duration: context.motion.fast,
      constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
      decoration: BoxDecoration(
        color: state?.highlighted ?? false ? colors.pressOverlay : null,
        border: divider
            ? Border(bottom: BorderSide(color: colors.borderSubtle))
            : null,
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            Icon(
              leading,
              size: AtchaIcons.scaled(context, AtchaIcons.size),
              color: destructive ? colors.error : colors.textSecondary,
            ),
            const SizedBox(width: AtchaSpace.lg),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: type.body.copyWith(color: titleColor)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: type.bodySmall.copyWith(color: colors.textTertiary),
                  ),
                ],
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AtchaSpace.md),
            Text(
              value!,
              style: type.bodySmall.copyWith(color: colors.textTertiary),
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
              size: AtchaIcons.scaled(context, 18),
              color: colors.textTertiary,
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
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      toggled: value,
      selectionHaptic: true,
      scaleOnPress: false,
      borderRadius: BorderRadius.zero,
      semanticLabel: subtitle == null ? title : '$title. $subtitle',
      excludeChildSemantics: true,
      builder: (context, state) => Opacity(
        opacity: state.enabled ? 1 : 0.38,
        child: Container(
          constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
          decoration: BoxDecoration(
            border: divider
                ? Border(bottom: BorderSide(color: colors.borderSubtle))
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: type.body.copyWith(color: colors.textPrimary),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: type.bodySmall.copyWith(
                          color: colors.textTertiary,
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

/// Square photo tile for memories. Falls back to a quiet placeholder while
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
  });

  final String semanticLabel;
  final ImageProvider? image;
  final VoidCallback? onPressed;
  final int? moreCount;
  final double aspectRatio;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = Container(
      color: colors.surfaceSecondary,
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
          color: colors.surfaceSecondary,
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
      child: ClipRRect(
        borderRadius: AtchaRadius.mdAll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (more != null && more > 0)
              ColoredBox(
                color: colors.surfaceInverse.withValues(alpha: 0.55),
                child: Center(
                  child: Text(
                    context.l10n.mediaTileMore(more),
                    style: context.type.quote.copyWith(
                      color: colors.textOnInverse,
                    ),
                  ),
                ),
              ),
          ],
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
      builder: (context, state) => tile,
    );
  }
}
