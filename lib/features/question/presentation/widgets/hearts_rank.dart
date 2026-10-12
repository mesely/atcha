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
    final en = Localizations.localeOf(context).languageCode == 'en';
    final v = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            v == null
                ? (en ? 'Tap the hearts' : 'Kalplere dokun')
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
                  semanticLabel: en ? '$i hearts' : '$i kalp',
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

/// One heart of the scale: a glass heart [level] fifths full, so each
/// choice shows how much it means (1/5 … 5/5), in the theme's glass.
class _GlassHeart extends StatelessWidget {
  const _GlassHeart({required this.level, required this.fallback});

  final int level;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final theme = context.colors.variant == AtchaThemeVariant.red
        ? 'red'
        : 'sun';
    return Image.asset(
      'assets/hearts/heart_${level}_$theme.webp',
      width: 44,
      height: 42,
      cacheWidth: 132,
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
    final en = Localizations.localeOf(context).languageCode == 'en';
    return AtchaPressable(
      key: const ValueKey('heart-0'),
      semanticLabel: en ? 'No hearts' : 'Hiç kalp yok',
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
              en ? 'None' : 'Hiç',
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
  final en = Localizations.localeOf(context).languageCode == 'en';
  if (value <= 0) return en ? 'No hearts' : 'Kalp yok';
  return en ? '$value ${value == 1 ? 'heart' : 'hearts'}' : '$value kalp';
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
    final en = lang == 'en';
    final ink = widget.onPaper ? colors.onPaper : colors.textPrimary;
    final soft = widget.onPaper
        ? colors.onPaperSecondary
        : colors.textSecondary;
    final accent = widget.accent ?? colors.rose;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          en ? 'Most important at the top' : 'En önemlisi en üstte',
          textAlign: TextAlign.center,
          style: type.footnote.copyWith(color: soft),
        ),
        const SizedBox(height: AtchaSpace.sm),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _move,
          children: [
            for (final (i, id) in _order.indexed)
              Padding(
                key: ValueKey('rank-$id'),
                padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
                child: ReorderableDelayedDragStartListener(
                  index: i,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.only(left: AtchaSpace.md),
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
                          semanticLabel: en ? 'Move up' : 'Yukarı taşı',
                          onPressed: i == 0 ? null : () => _move(i, i - 1),
                        ),
                        AtchaIconButton(
                          icon: AtchaIcons.chevronDown,
                          semanticLabel: en ? 'Move down' : 'Aşağı taşı',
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
            label: en ? 'This is my order' : 'Sıralamam bu',
            icon: AtchaIcons.check,
            onPressed: () => widget.onChanged(List.of(_order)),
          ),
        ],
      ],
    );
  }
}
