import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../domain/activity_item.dart';
import '../../domain/answer_rules.dart';
import 'hearts_rank.dart';
import 'session_faces.dart';

/// The input for one answer, chosen by the item's format, in the Atölye
/// language: the answer is something you put on paper.
///
/// * text: a sheet of ruled writing paper, focused on open
/// * choice: lettered options; the chosen one turns to paper
/// * binary: the split, two opposed halves with "ya da" between
/// * scale: five round felt buttons on a stitched line, the chosen one paper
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
          accent: accent,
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
              if (i > 0) const SizedBox(height: 10),
              _PickTile(
                label: option.label.resolve(lang),
                selected: option.id == selected,
                dimmed: selected != null && option.id != selected,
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
          accent: accent,
        );
      case AnswerFormat.rank:
        return RankComposer(
          item: item,
          value: switch (value) {
            RankAnswer(:final order) => order,
            _ => null,
          },
          onChanged: (order) => onChanged(RankAnswer(order)),
          accent: accent,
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
          accent: accent,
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
                partner: false,
                selected: pick == WhoPick.me,
                onPressed: () => onChanged(const WhoAnswer(WhoPick.me)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _WhoTile(
                label: partnerName,
                partner: true,
                selected: pick == WhoPick.partner,
                onPressed: () => onChanged(const WhoAnswer(WhoPick.partner)),
              ),
            ),
          ],
        );
    }
  }
}

// ───────────────────────────── shared tile ─────────────────────────────

/// An option you can pick: felt while it is one of several, paper once it is
/// the one you chose (lifted, a little aslant, ink text).
class _PickTile extends StatelessWidget {
  const _PickTile({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.dimmed = false,
    this.leading,
  });

  final String label;
  final bool selected;
  final bool dimmed;
  final VoidCallback onPressed;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final text = Text(
      label,
      style: AtType.lead.copyWith(
        fontSize: 19,
        height: 26 / 19,
        color: selected ? at.ink : at.ivory,
      ),
    );
    final row = Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        Expanded(child: text),
        if (selected) ...[
          const SizedBox(width: 10),
          AtIcon(AtIcons.check, size: 22, color: at.ink),
        ],
      ],
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(18),
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.015 : (dimmed ? 0.985 : 1),
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: dimmed ? .62 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: selected
                ? AtPaper(
                    radius: 18,
                    stitched: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: row,
                  )
                : AtFelt(
                    radius: 18,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: row,
                  ),
          ),
        ),
      ),
    );
  }
}

/// A, B, C, D: the option's letter in a small coin.
class _Letter extends StatelessWidget {
  const _Letter({required this.index, required this.selected});

  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(AtHue.saffron);
    return AnimatedContainer(
      duration: context.motion.base,
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? tone.ink : at.ivory.withValues(alpha: .08),
      ),
      child: Text(
        String.fromCharCode(0x41 + index),
        textScaler: TextScaler.noScaling,
        style: AtType.cap.copyWith(
          fontWeight: FontWeight.w600,
          color: selected ? const Color(0xFF2B0B17) : at.ivory2,
        ),
      ),
    );
  }
}

// ───────────────────────────── text ─────────────────────────────

/// Ruled writing paper: you write on the paper card in wine ink, on its
/// lines (the board's `.ruled`: a rule every 34 px, the first 41 px down).
class LetterComposer extends StatelessWidget {
  const LetterComposer({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hint,
    this.autofocus = false,
    this.minLines = 6,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;
  final int minLines;

  static const double _line = 34;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final scaler = MediaQuery.textScalerOf(context);
    final style = AtType.lead.copyWith(
      fontSize: 22,
      height: _line / 22,
      color: at.ink,
    );
    final line = scaler.scale(_line);
    const padding = EdgeInsets.fromLTRB(24, 22, 24, 22);
    return AtPaper(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RulesPainter(
                  line: line,
                  offset: scaler.scale(8),
                  color: const Color(0x387A5560),
                ),
              ),
            ),
          ),
          Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller,
                  autofocus: autofocus,
                  minLines: minLines,
                  maxLines: null,
                  maxLength: AnswerRules.maxTextLength,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  style: style,
                  cursorColor: at.ink,
                  cursorHeight: 26,
                  cursorRadius: const Radius.circular(1),
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    hintText: hint,
                    hintStyle: style.copyWith(color: at.ink3),
                  ),
                  onChanged: onChanged,
                ),
                // The count says nothing until it matters.
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final used = controller.text.characters.length;
                    final left = AnswerRules.maxTextLength - used;
                    if (left > 120) return const SizedBox.shrink();
                    return Semantics(
                      label: context.l10n.charactersRemaining(left),
                      excludeSemantics: true,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '$used / ${AnswerRules.maxTextLength}',
                          textAlign: TextAlign.end,
                          style: AtType.cap.copyWith(color: at.ink3),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesPainter extends CustomPainter {
  const _RulesPainter({
    required this.line,
    required this.offset,
    required this.color,
  });

  final double line;
  final double offset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    // `repeating-linear-gradient(transparent 0 33px, rule 33px 34px)`, moved
    // 8 px down: a one-pixel rule at the end of every line.
    for (var y = offset + line - 1; y < size.height; y += line) {
      canvas.drawLine(Offset(0, y + .5), Offset(size.width, y + .5), paint);
    }
  }

  @override
  bool shouldRepaint(_RulesPainter old) =>
      old.line != line || old.offset != offset || old.color != color;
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
    final at = context.at;
    Widget half(int i) => _SplitHalf(
      label: labels[i],
      side: i,
      selected: selected == i,
      dimmed: selected != null && selected != i,
      onPressed: () => onSelected(i),
    );
    // Large text: the halves stack (each option gets the full width, so a
    // word never breaks inside itself); "ya da" sits between them.
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    final or = IgnorePointer(
      child: Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: at.hue(AtHue.saffron).ink,
          border: Border.all(color: at.sun ? at.wine2 : at.wine1, width: 4),
        ),
        child: Text(
          context.l10n.faceOr,
          textScaler: TextScaler.noScaling,
          style: AtType.cap.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2B0B17),
          ),
        ),
      ),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        if (stacked)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              IntrinsicHeight(child: half(0)),
              const SizedBox(height: 14),
              IntrinsicHeight(child: half(1)),
            ],
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: half(0)),
                const SizedBox(width: 12),
                Expanded(child: half(1)),
              ],
            ),
          ),
        or,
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
  });

  final String label;
  final int side;
  final bool selected;
  final bool dimmed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final first = side == 0;
    final text = Text(
      label,
      textAlign: first ? TextAlign.start : TextAlign.end,
      style: AtType.h3.copyWith(
        fontSize: 24,
        height: 30 / 24,
        color: selected ? at.ink : at.ivory,
      ),
    );
    final body = Column(
      crossAxisAlignment: first
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Text(
          first ? 'A' : 'B',
          style: AtType.eyebrow.copyWith(color: selected ? at.ink2 : at.ivory3),
        ),
        const Spacer(),
        text,
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: motion.base,
          child: selected
              ? AtIcon(
                  AtIcons.check,
                  key: const ValueKey('on'),
                  color: at.ink,
                ).atchaPop()
              : Container(
                  key: const ValueKey('off'),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: at.ivory.withValues(alpha: .3),
                      width: 1.5,
                    ),
                  ),
                ),
        ),
      ],
    );
    final pad = EdgeInsetsDirectional.fromSTEB(
      first ? 18 : 30,
      18,
      first ? 30 : 18,
      18,
    );
    // The board's half is 152 tall inside its padding; a long option (or large
    // text) makes it taller rather than overflowing.
    final tall = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 152),
      child: IntrinsicHeight(child: body),
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.03 : (dimmed ? .96 : 1),
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: dimmed ? .6 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 188),
            child: selected
                ? AtPaper(
                    tilt: first ? -1.2 : 1.2,
                    stitched: false,
                    padding: pad,
                    child: tall,
                  )
                : AtFelt(radius: 22, padding: pad, child: tall),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── scale ─────────────────────────────

/// Five round buttons on a stitched line. The chosen one turns to paper and
/// grows, and the choice is read out large above, with the nearer end's
/// feeling.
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
    final at = context.at;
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
                  scale: Tween(begin: .8, end: 1.0).animate(a),
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: Text(
                  v == null ? '·' : '$v',
                  key: ValueKey(v),
                  textScaler: AtchaType.heroNumeralScaler(context),
                  style: AtType.numXl.copyWith(
                    fontSize: 64,
                    height: 1.05,
                    color: v == null ? at.ivory3 : at.ivory,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AtType.lead.copyWith(
                  fontSize: 19,
                  height: 26 / 19,
                  fontStyle: FontStyle.italic,
                  color: v == null ? at.ivory3 : at.ivory2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: CustomPaint(
                  painter: _DashedLine(at.rule),
                  size: const Size.fromHeight(2),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 1; i <= 5; i++)
                    _Coin(
                      value: i,
                      selected: v == i,
                      onPressed: () => onChanged(i),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                minLabel,
                style: AtType.cap.copyWith(color: at.ivory2),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                maxLabel,
                textAlign: TextAlign.end,
                style: AtType.cap.copyWith(color: at.ivory2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashedLine extends CustomPainter {
  const _DashedLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, 1),
        Offset(math.min(x + 5, size.width), 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => old.color != color;
}

class _Coin extends StatelessWidget {
  const _Coin({
    required this.value,
    required this.selected,
    required this.onPressed,
  });

  final int value;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final size = selected ? 60.0 : 48.0;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: '$value',
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(32),
      builder: (context, state) => SizedBox.square(
        dimension: 60,
        child: Center(
          child: AnimatedContainer(
            duration: motion.slow,
            curve: motion.snapCurve,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? at.paper : at.felt,
              border: selected
                  ? null
                  : Border.all(
                      color: at.ivory.withValues(alpha: .12),
                      width: 1.2,
                    ),
              boxShadow: selected
                  ? const [
                      BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
                      BoxShadow(
                        color: Color(0xB30A0005),
                        offset: Offset(0, 12),
                        blurRadius: 18,
                        spreadRadius: -10,
                      ),
                    ]
                  : null,
            ),
            child: Text(
              '$value',
              textScaler: TextScaler.noScaling,
              style: AtType.lead.copyWith(
                fontSize: selected ? 26 : 21,
                height: 1,
                color: selected ? at.ink : at.ivory,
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
/// person's face and name. The chosen one becomes paper.
class _WhoTile extends StatelessWidget {
  const _WhoTile({
    required this.label,
    required this.partner,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool partner;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SessionFace(
          partner: partner,
          size: 64,
          onPaper: selected,
          ringWidth: 3,
        ),
        const SizedBox(height: 14),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AtType.rowTitle.copyWith(
            fontSize: 16,
            color: selected ? at.ink : at.ivory,
          ),
        ),
      ],
    );
    const pad = EdgeInsets.symmetric(horizontal: 12, vertical: 22);
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      minSize: const Size(double.infinity, 56),
      builder: (context, state) => AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.03 : 1,
        child: selected
            ? AtPaper(
                tilt: partner ? 1.2 : -1.2,
                stitched: false,
                padding: pad,
                child: SizedBox(width: double.infinity, child: body),
              )
            : AtFelt(
                radius: 22,
                padding: pad,
                child: SizedBox(width: double.infinity, child: body),
              ),
      ),
    );
  }
}
