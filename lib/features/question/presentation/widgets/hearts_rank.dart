import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../domain/activity_item.dart';

/// One to five glass hearts (1/5 … 5/5). "Kaç Kalp?" starts at one heart;
/// only the monthly check-in keeps an explicit "Hiç" ([allowZero]).
class HeartsComposer extends StatelessWidget {
  const HeartsComposer({
    super.key,
    required this.value,
    required this.onChanged,
    this.minLabel = '',
    this.maxLabel = '',
    this.accent,
    this.onPaper = false,
    this.allowZero = false,
  });

  final int? value;
  final ValueChanged<int> onChanged;

  /// Show the "Hiç" chip (0 hearts). Off for Kaç Kalp? answers.
  final bool allowZero;
  final String minLabel;
  final String maxLabel;
  final Color? accent;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final ink = onPaper ? colors.onPaper : colors.textPrimary;
    final soft = onPaper ? colors.onPaperSecondary : colors.textSecondary;
    final heart = accent ?? colors.rose;
    final v = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            v == null
                ? (context.l10n.heartsTapHearts)
                : heartsLabel(context, v),
            textAlign: TextAlign.center,
            style: type.headline.copyWith(color: v == null ? soft : ink),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (allowZero) ...[
                _ZeroChip(
                  selected: v == 0,
                  color: heart,
                  ink: ink,
                  onPressed: () => onChanged(0),
                ),
                const SizedBox(width: AtchaSpace.xs),
              ],
              for (var i = 1; i <= 5; i++)
                AtchaPressable(
                  key: ValueKey('heart-$i'),
                  semanticLabel: context.l10n.heartsHearts(i),
                  selected: v != null && v >= i,
                  haptic: AtchaHaptic.selection,
                  borderRadius: AtchaRadius.pillAll,
                  onPressed: () => onChanged(i),
                  builder: (context, state) => SizedBox.square(
                    dimension: 52,
                    child: Center(
                      child: AnimatedScale(
                        duration: context.motion.fast,
                        scale: v == i ? 1.14 : 1,
                        child: AnimatedOpacity(
                          duration: context.motion.fast,
                          // The chosen heart stands out; the rest of the
                          // scale stays readable behind it.
                          opacity: v == null || v == i ? 1 : 0.45,
                          child: _GlassHeart(
                            level: i,
                            fallback: Icon(
                              v != null && v >= i
                                  ? AtchaIcons.heartFill
                                  : AtchaIcons.heart,
                              size: 34,
                              color: v != null && v >= i
                                  ? heart
                                  : soft.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (minLabel.isNotEmpty || maxLabel.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  minLabel,
                  style: type.caption.copyWith(color: soft),
                ),
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Text(
                  maxLabel,
                  textAlign: TextAlign.end,
                  style: type.caption.copyWith(color: soft),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A Kaç Kalp? answer as the scale it was given on: the five glass hearts,
/// the chosen one clear and the rest faint behind it, no "3 kalp" on
/// screen. Screen readers hear the number ([heartsLabel]). An old 0
/// (before 1.0.6) shows every heart faint.
class HeartsAnswer extends StatelessWidget {
  const HeartsAnswer({super.key, required this.value, this.size = 20});

  final int value;

  /// Width of one heart.
  final double size;

  @override
  Widget build(BuildContext context) {
    final soft = context.colors.textTertiary;
    return Semantics(
      label: heartsLabel(context, value),
      excludeSemantics: true,
      // Narrow columns (two cards side by side) shrink the row, never clip it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Opacity(
                opacity: i == value ? 1 : 0.28,
                child: _GlassHeart(
                  level: i,
                  width: size,
                  fallback: Icon(
                    i == value ? AtchaIcons.heartFill : AtchaIcons.heart,
                    size: size * 0.8,
                    color: i == value ? context.colors.rose : soft,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One heart of the scale: a glass heart [level] fifths full, so each
/// choice shows how much it means (1/5 … 5/5), in the theme's glass.
class _GlassHeart extends StatelessWidget {
  const _GlassHeart({
    required this.level,
    required this.fallback,
    this.width = 44,
  });

  final int level;
  final Widget fallback;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = context.colors.variant == AtchaThemeVariant.red
        ? 'red'
        : 'sun';
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      'assets/hearts/heart_${level}_$theme.webp',
      width: width,
      // The asset's own proportion (240 × 228).
      height: width * 228 / 240,
      // Decoded at the drawn size (the composer's 44 → 132 at 3×).
      cacheWidth: (width * dpr).ceil().clamp(32, 240),
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (context, _, _) => fallback,
    );
  }
}

class _ZeroChip extends StatelessWidget {
  const _ZeroChip({
    required this.selected,
    required this.color,
    required this.ink,
    required this.onPressed,
  });

  final bool selected;
  final Color color;
  final Color ink;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AtchaPressable(
      key: const ValueKey('heart-0'),
      semanticLabel: context.l10n.heartsNoHearts,
      selected: selected,
      haptic: AtchaHaptic.selection,
      borderRadius: AtchaRadius.pillAll,
      onPressed: onPressed,
      builder: (context, state) => SizedBox(
        height: 52,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.md,
              vertical: AtchaSpace.xs + 2,
            ),
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.pillAll,
              color: selected ? color.withValues(alpha: 0.18) : null,
              border: Border.all(
                color: selected ? color : ink.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              context.l10n.heartsNone,
              style: context.type.footnote.copyWith(color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// "3 kalp" / "Kalp yok".
String heartsLabel(BuildContext context, int value) {
  if (value <= 0) return context.l10n.heartsNoHearts;
  return context.l10n.heartsText(value);
}

/// The answer as a row of hearts: "♥♥♥♡♡".
String heartsGlyphs(int value) =>
    '${'♥' * value.clamp(0, 5)}${'♡' * (5 - value.clamp(0, 5))}';

/// "1. Deniz · 2. Yemek · 3. Huzur · 4. Gezmek".
String rankText(ActivityItem item, List<String> order, String lang) => [
  for (final (i, id) in order.indexed)
    '${i + 1}. ${item.option(id)?.label.resolve(lang) ?? ''}',
].join(' · ');

/// "Sırala": drag the options (or use the arrows) into your own order,
/// most important first, then confirm it. Nothing is an answer until the
/// person says so: opening, rebuilding or a new item never emits one (the
/// quick-fire rounds send a value the moment it changes). Once a ranking
/// is confirmed ([value] set), each move updates it.
class RankComposer extends StatefulWidget {
  const RankComposer({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
    this.accent,
    this.onPaper = false,
  });

  final ActivityItem item;
  final List<String>? value;
  final ValueChanged<List<String>> onChanged;
  final Color? accent;
  final bool onPaper;

  @override
  State<RankComposer> createState() => _RankComposerState();
}

class _RankComposerState extends State<RankComposer> {
  /// The order on screen: the confirmed answer, or a draft that starts in
  /// the item's own order.
  late List<String> _order = _initial();

  List<String> _initial() =>
      List.of(widget.value ?? [for (final o in widget.item.options) o.id]);

  @override
  void didUpdateWidget(RankComposer old) {
    super.didUpdateWidget(old);
    if (old.item.id != widget.item.id) _order = _initial();
  }

  void _move(int from, int to) {
    if (to < 0 || to >= _order.length || from == to) return;
    setState(() {
      final id = _order.removeAt(from);
      _order.insert(to, id);
    });
    unawaited(HapticFeedback.selectionClick());
    // A draft stays a draft until confirmed.
    if (widget.value != null) widget.onChanged(List.of(_order));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final ink = widget.onPaper ? colors.onPaper : colors.textPrimary;
    final soft = widget.onPaper
        ? colors.onPaperSecondary
        : colors.textSecondary;
    final accent = widget.accent ?? colors.rose;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.heartsMostImportantAtTop,
          textAlign: TextAlign.center,
          style: type.footnote.copyWith(color: soft),
        ),
        const SizedBox(height: AtchaSpace.sm),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _move,
          // The row you are dragging lifts off the page.
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, child) => Transform.scale(
              scale: 1 + 0.03 * Curves.easeOut.transform(animation.value),
              child: Material(
                color: Colors.transparent,
                elevation: 8 * animation.value,
                shadowColor: Colors.black.withValues(alpha: 0.5),
                borderRadius: AtchaRadius.mdAll,
                child: child,
              ),
            ),
            child: child,
          ),
          children: [
            for (final (i, id) in _order.indexed)
              Padding(
                key: ValueKey('rank-$id'),
                padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
                child: ReorderableDelayedDragStartListener(
                  index: i,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.only(left: AtchaSpace.xs),
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.mdAll,
                      color: (widget.onPaper ? colors.onPaper : ink).withValues(
                        alpha: 0.06,
                      ),
                      border: Border.all(
                        color: i == 0
                            ? accent.withValues(alpha: 0.7)
                            : ink.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Grab here and drag: no waiting, no long press.
                        ReorderableDragStartListener(
                          index: i,
                          child: Container(
                            key: ValueKey('rank-handle-$id'),
                            width: 36,
                            height: 56,
                            alignment: Alignment.center,
                            child: Icon(
                              AtchaIcons.dragHandle,
                              size: 22,
                              color: soft,
                            ),
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.xs),
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 0
                                ? accent
                                : ink.withValues(alpha: 0.12),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: type.footnote.copyWith(
                              color: i == 0 ? colors.onAction : ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.md),
                        Expanded(
                          child: Text(
                            widget.item.option(id)?.label.resolve(lang) ?? '',
                            style: type.bodyStrong.copyWith(color: ink),
                          ),
                        ),
                        AtchaIconButton(
                          icon: AtchaIcons.chevronUp,
                          semanticLabel: context.l10n.heartsMoveUp,
                          onPressed: i == 0 ? null : () => _move(i, i - 1),
                        ),
                        AtchaIconButton(
                          icon: AtchaIcons.chevronDown,
                          semanticLabel: context.l10n.heartsMoveDown,
                          onPressed: i == _order.length - 1
                              ? null
                              : () => _move(i, i + 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.value == null) ...[
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.primary(
            key: const ValueKey('rank-confirm'),
            label: context.l10n.heartsThisMyOrder,
            icon: AtchaIcons.check,
            onPressed: () => widget.onChanged(List.of(_order)),
          ),
        ],
      ],
    );
  }
}
