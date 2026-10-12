import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../domain/activity_item.dart';
import '../../domain/answer_rules.dart';
import 'hearts_rank.dart';

/// The input for one answer, chosen by the item's format.
///
/// * text: a sheet of ruled letter paper, focused on open
/// * choice: lettered options that turn to paper when chosen
/// * binary: the split, two opposed halves with "ya da" between
/// * scale: five coins on a track, the chosen one read out large
/// * who: two people, you and your partner
///
/// Each selection springs, plays a selection haptic and stays honest under
/// reduced motion (static end states).
class AnswerComposer extends StatelessWidget {
  const AnswerComposer({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
    required this.textController,
    required this.yourName,
    required this.partnerName,
    this.autofocus = false,
    this.accent,
  });

  final ActivityItem item;
  final AnswerValue? value;

  /// Raw composer value (text untrimmed, so the draft keeps exactly what was
  /// typed); null while nothing valid is chosen.
  final ValueChanged<AnswerValue?> onChanged;
  final TextEditingController textController;
  final String yourName;
  final String partnerName;
  final bool autofocus;

  /// The format's hue for outlines and glows.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final tint = accent;
    switch (item.format) {
      case AnswerFormat.text:
        return LetterComposer(
          controller: textController,
          autofocus: autofocus,
          hint: l10n.answerTextHint,
          onChanged: (text) =>
              onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
        );
      case AnswerFormat.binary when item.options.length == 2:
        final selected = switch (value) {
          ChoiceAnswer(:final optionId) => optionId,
          _ => null,
        };
        return SplitComposer(
          labels: [for (final o in item.options) o.label.resolve(lang)],
          selected: selected == null
              ? null
              : item.options.indexWhere((o) => o.id == selected),
          accent: tint,
          onSelected: (i) => onChanged(ChoiceAnswer(item.options[i].id)),
        );
      case AnswerFormat.choice:
      case AnswerFormat.binary:
        final selected = switch (value) {
          ChoiceAnswer(:final optionId) => optionId,
          _ => null,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, option) in item.options.indexed) ...[
              if (i > 0) const SizedBox(height: AtchaSpace.sm),
              AnswerOptionTile(
                label: option.label.resolve(lang),
                selected: option.id == selected,
                accent: tint,
                leading: _Letter(index: i, selected: option.id == selected),
                onPressed: () => onChanged(ChoiceAnswer(option.id)),
              ).atchaEntrance(index: i),
            ],
          ],
        );
      case AnswerFormat.scale when item.hearts:
        return HeartsComposer(
          value: switch (value) {
            ScaleAnswer(value: final v) => v,
            _ => null,
          },
          onChanged: (v) => onChanged(ScaleAnswer(v)),
          minLabel: item.scaleMin?.resolve(lang) ?? '',
          maxLabel: item.scaleMax?.resolve(lang) ?? '',
          accent: tint,
        );
      case AnswerFormat.rank:
        return RankComposer(
          item: item,
          value: switch (value) {
            RankAnswer(:final order) => order,
            _ => null,
          },
          onChanged: (order) => onChanged(RankAnswer(order)),
          accent: tint,
        );
      case AnswerFormat.scale:
        return ScaleComposer(
          value: switch (value) {
            ScaleAnswer(value: final v) => v,
            _ => null,
          },
          onChanged: (v) => onChanged(ScaleAnswer(v)),
          minLabel: item.scaleMin?.resolve(lang) ?? '',
          maxLabel: item.scaleMax?.resolve(lang) ?? '',
          accent: tint,
        );
      case AnswerFormat.who:
        final pick = switch (value) {
          WhoAnswer(:final pick) => pick,
          _ => null,
        };
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _WhoTile(
                label: l10n.answerWhoMe,
                avatarName: yourName,
                role: AvatarRole.you,
                selected: pick == WhoPick.me,
                onPressed: () => onChanged(const WhoAnswer(WhoPick.me)),
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: _WhoTile(
                label: partnerName,
                avatarName: partnerName,
                role: AvatarRole.partner,
                selected: pick == WhoPick.partner,
                onPressed: () => onChanged(const WhoAnswer(WhoPick.partner)),
              ),
            ),
          ],
        );
    }
  }
}

/// A, B, C, D: the option's letter in a small coin.
class _Letter extends StatelessWidget {
  const _Letter({required this.index, required this.selected});

  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: context.motion.base,
      width: AtchaSpace.x2l - AtchaSpace.xs,
      height: AtchaSpace.x2l - AtchaSpace.xs,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected
            ? colors.paperSelection
            : colors.textPrimary.withValues(alpha: 0.08),
      ),
      child: Text(
        String.fromCharCode(0x41 + index),
        textScaler: TextScaler.noScaling,
        style: context.type.caption.copyWith(
          color: selected ? colors.onPaperSelection : colors.textSecondary,
        ),
      ),
    );
  }
}

// ───────────────────────────── text ─────────────────────────────

/// Ruled letter paper: you write on the ivory sheet, in wine ink, on its
/// lines. A guess about your partner gets a rose margin and rose rules.
class LetterComposer extends StatelessWidget {
  const LetterComposer({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hint,
    this.autofocus = false,
    this.guess = false,
    this.minLines = 6,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;
  final bool guess;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final style = type.quote.copyWith(color: colors.onPaper);
    final scaler = MediaQuery.textScalerOf(context);
    final line = scaler.scale(style.fontSize!) * style.height!;
    final rule = guess ? colors.roseDeep : colors.onPaper;
    return PaperCard(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl + AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.xl,
        AtchaSpace.md,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RulesPainter(
                  line: line,
                  color: rule.withValues(alpha: guess ? 0.16 : 0.09),
                  margin: colors.roseDeep.withValues(alpha: guess ? 0.5 : 0.22),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Builder(
                builder: (context) => TextField(
                  controller: controller,
                  autofocus: autofocus,
                  minLines: minLines,
                  maxLines: null,
                  maxLength: AnswerRules.maxTextLength,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  style: style,
                  cursorColor: guess ? colors.roseDeep : colors.wine700,
                  decoration: atchaBareInputDecoration(context, hint: hint)
                      .copyWith(
                        hintStyle: style.copyWith(
                          color: colors.onPaperTertiary,
                        ),
                      ),
                  onChanged: onChanged,
                ),
              ),
              const SizedBox(height: AtchaSpace.sm),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final used = controller.text.characters.length;
                  return Semantics(
                    label: context.l10n.charactersRemaining(
                      AnswerRules.maxTextLength - used,
                    ),
                    excludeSemantics: true,
                    child: Text(
                      '$used / ${AnswerRules.maxTextLength}',
                      textAlign: TextAlign.end,
                      style: type
                          .tabular(type.caption)
                          .copyWith(color: colors.onPaperTertiary),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RulesPainter extends CustomPainter {
  const _RulesPainter({
    required this.line,
    required this.color,
    required this.margin,
  });

  final double line;
  final Color color;
  final Color margin;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    // Under each line of text, a little below the baseline.
    for (var y = line - 3; y < size.height - AtchaSpace.lg; y += line) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // The red margin of a school notebook, softened to rose.
    canvas.drawLine(
      const Offset(-AtchaSpace.md, -AtchaSpace.lg),
      Offset(-AtchaSpace.md, size.height + AtchaSpace.md),
      Paint()
        ..color = margin
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_RulesPainter old) =>
      old.line != line || old.color != color || old.margin != margin;
}

// ───────────────────────────── binary ─────────────────────────────

/// Would-you-rather: two tall opposed halves. The chosen one becomes paper
/// and leans forward; the other steps back.
class SplitComposer extends StatelessWidget {
  const SplitComposer({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.accent,
  });

  final List<String> labels;
  final int? selected;
  final ValueChanged<int> onSelected;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const disc = AtchaSpace.x3l;
    Widget half(int i) => _SplitHalf(
      label: labels[i],
      side: i,
      selected: selected == i,
      dimmed: selected != null && selected != i,
      accent: accent,
      onPressed: () => onSelected(i),
    );
    // Large text: the halves stack (each option gets the full width, so a
    // word never breaks inside itself); "ya da" sits between them.
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (stacked)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              IntrinsicHeight(child: half(0)),
              const SizedBox(height: AtchaSpace.md),
              IntrinsicHeight(child: half(1)),
            ],
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: half(0)),
                const SizedBox(width: AtchaSpace.md),
                Expanded(child: half(1)),
              ],
            ),
          ),
        IgnorePointer(
          child: Container(
            width: disc,
            height: disc,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors.stageActionGradient.colors,
              ),
              border: Border.all(
                color: colors.backgroundPrimary,
                width: AtchaSpace.xs,
              ),
              boxShadow: colors.floatingShadow,
            ),
            child: Text(
              context.l10n.faceOr,
              textScaler: TextScaler.noScaling,
              style: context.type.caption.copyWith(color: colors.onStageAction),
            ),
          ),
        ),
      ],
    );
  }
}

class _SplitHalf extends StatelessWidget {
  const _SplitHalf({
    required this.label,
    required this.side,
    required this.selected,
    required this.dimmed,
    required this.onPressed,
    this.accent,
  });

  final String label;
  final int side;
  final bool selected;
  final bool dimmed;
  final Color? accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final first = side == 0;
    final ink = selected ? colors.onPaper : colors.textPrimary;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.03 : (dimmed ? 0.95 : 1),
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: dimmed ? 0.55 : 1,
          child: AnimatedContainer(
            duration: motion.slow,
            curve: motion.snapCurve,
            constraints: const BoxConstraints(
              minHeight: AtchaSpace.x5l * 2 + AtchaSpace.xl,
            ),
            padding: EdgeInsetsDirectional.fromSTEB(
              first ? AtchaSpace.lg : AtchaSpace.x2l,
              AtchaSpace.lg,
              first ? AtchaSpace.x2l : AtchaSpace.lg,
              AtchaSpace.lg,
            ),
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.lgAll,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: selected
                    ? [colors.paperHighlight, colors.paper]
                    : [
                        colors.textPrimary.withValues(
                          alpha: state.highlighted ? 0.12 : 0.08,
                        ),
                        colors.textPrimary.withValues(alpha: 0.03),
                      ],
              ),
              border: Border.all(
                color: selected
                    ? colors.paperBorder
                    : (accent ?? colors.textPrimary).withValues(alpha: 0.16),
              ),
              boxShadow: selected
                  ? [
                      ...colors.paperShadow,
                      ...colors.glowShadow(
                        accent ?? colors.rose,
                        strength: 0.5,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: first
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: first
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.end,
                  children: [
                    Text(
                      first ? 'A' : 'B',
                      style: context.type.overline.copyWith(
                        color: selected
                            ? colors.onPaperTertiary
                            : colors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  label,
                  textAlign: first ? TextAlign.start : TextAlign.end,
                  style: context.type.title3.copyWith(color: ink),
                ),
                const SizedBox(height: AtchaSpace.md),
                AnimatedSwitcher(
                  duration: motion.base,
                  child: selected
                      ? Icon(
                          AtchaIcons.checkFill,
                          key: const ValueKey('on'),
                          size: AtchaIcons.sizeLarge,
                          color: colors.wine700,
                        ).atchaPop()
                      : Container(
                          key: const ValueKey('off'),
                          width: AtchaIcons.sizeLarge,
                          height: AtchaIcons.sizeLarge,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.textPrimary.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── scale ─────────────────────────────

/// Five coins on a track. The chosen coin turns ivory and grows, and the
/// choice is read out large above, with the nearer end's feeling.
class ScaleComposer extends StatelessWidget {
  const ScaleComposer({
    super.key,
    required this.value,
    required this.onChanged,
    required this.minLabel,
    required this.maxLabel,
    this.accent,
  });

  final int? value;
  final ValueChanged<int> onChanged;
  final String minLabel;
  final String maxLabel;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final v = value;
    final label = v == null
        ? context.l10n.scalePickHint
        : v < 3
        ? minLabel
        : v > 3
        ? maxLabel
        : context.l10n.scaleMiddle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: context.motion.base,
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: Tween(begin: 0.8, end: 1.0).animate(a),
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: Text(
                  v == null ? '·' : '$v',
                  key: ValueKey(v),
                  style: type.numeral.copyWith(
                    color: v == null ? colors.textTertiary : colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AtchaSpace.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: type.callout.copyWith(
                  color: v == null ? colors.textTertiary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        SizedBox(
          height: AtchaSpace.x4l,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xl),
                child: Container(
                  height: AtchaSpace.xxs,
                  decoration: BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    gradient: LinearGradient(
                      colors: [
                        colors.textPrimary.withValues(alpha: 0.1),
                        (accent ?? colors.rose).withValues(alpha: 0.5),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 1; i <= 5; i++)
                    _Coin(
                      value: i,
                      selected: v == i,
                      accent: accent,
                      onPressed: () => onChanged(i),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                minLabel,
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
            ),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Text(
                maxLabel,
                textAlign: TextAlign.end,
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Coin extends StatelessWidget {
  const _Coin({
    required this.value,
    required this.selected,
    required this.onPressed,
    this.accent,
  });

  final int value;
  final bool selected;
  final VoidCallback onPressed;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final size = selected
        ? AtchaSpace.x3l + AtchaSpace.sm
        : AtchaSpace.x2l + AtchaSpace.xs;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: '$value',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => SizedBox.square(
        dimension: AtchaSpace.x4l - AtchaSpace.xs,
        child: Center(
          child: AnimatedContainer(
            duration: motion.slow,
            curve: motion.snapCurve,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [colors.paperHighlight, colors.paperShade],
                    )
                  : null,
              color: selected
                  ? null
                  : Color.alphaBlend(
                      colors.textPrimary.withValues(
                        alpha: state.highlighted ? 0.14 : 0.08,
                      ),
                      colors.backgroundPrimary,
                    ),
              border: Border.all(
                color: selected
                    ? colors.paperBorder
                    : colors.textPrimary.withValues(alpha: 0.2),
              ),
              boxShadow: selected
                  ? colors.glowShadow(accent ?? colors.rose, strength: 0.7)
                  : null,
            ),
            child: Text(
              '$value',
              textScaler: TextScaler.noScaling,
              style: context.type
                  .tabular(
                    selected ? context.type.headline : context.type.buttonSmall,
                  )
                  .copyWith(
                    color: selected ? colors.onPaper : colors.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── who ─────────────────────────────

/// One of the two people in a "who" question: a tall tile with the
/// person's mark and name. The chosen one becomes paper.
class _WhoTile extends StatelessWidget {
  const _WhoTile({
    required this.label,
    required this.avatarName,
    required this.role,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String avatarName;
  final AvatarRole role;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) => AnimatedContainer(
        duration: motion.slow,
        curve: motion.snapCurve,
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.xl,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [colors.paperHighlight, colors.paper],
                )
              : null,
          color: selected
              ? null
              : colors.textPrimary.withValues(
                  alpha: state.highlighted ? 0.12 : 0.06,
                ),
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(
            color: selected ? colors.paperBorder : colors.borderSubtle,
          ),
          boxShadow: selected ? colors.paperShadow : null,
        ),
        child: HeroScope(
          inverse: selected,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SessionAvatar(
                initial: avatarName,
                role: role,
                size: AtchaSpace.x4l,
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                label,
                textAlign: TextAlign.center,
                style: (selected ? context.type.bodyStrong : context.type.body)
                    .copyWith(
                      color: selected ? colors.onPaper : colors.textPrimary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
