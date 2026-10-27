import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import 'bab_frame.dart';

/// The board's felt tile (`bab_scale`): a deep felt with a hard 3 pt shadow
/// under it; the chosen one is a paper tile, taller and raised.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.selected,
    required this.child,
    this.height = 62,
    this.pickedHeight = 74,
  });

  final bool selected;
  final Widget child;
  final double height;
  final double pickedHeight;

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    return AnimatedContainer(
      duration: motion.durationSmall,
      curve: motion.curveExpressive,
      height: selected ? pickedHeight : height,
      transform: Matrix4.translationValues(0, selected ? -6 : 0, 0),
      decoration: BoxDecoration(
        color: selected ? at.paper : at.felt,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: selected ? const Color(0xFFB99F90) : const Color(0x59000000),
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: BabTileLight(
          _radius,
          selected ? const Color(0xFFFFFFFF) : const Color(0x1AFFEFE4),
        ),
        child: child,
      ),
    );
  }
}

/// Five places to stand, from "Hiç" to "Hemen hep": felt tiles in a row, the
/// chosen one lifted onto paper, the two ends said in words under them. A
/// heart is one person's appraisal of one named thing this month; it is a
/// place to stand, never a score, and the screen reader hears the word.
class HeartWordScale extends StatelessWidget {
  const HeartWordScale({
    super.key,
    required this.value,
    required this.onChanged,
    this.bust = AtPeekWho.hilo,
  });

  /// 1…5, or null before a choice.
  final int? value;
  final ValueChanged<int> onChanged;

  /// Whose head looks over the tiles.
  final AtPeekWho bust;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final chosen = value;
    final art = babRoomForArt(context);
    return Padding(
      padding: EdgeInsets.only(top: art ? 120 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              if (art)
                AtPeek(
                  who: bust,
                  size: 104,
                  tilt: 4,
                  top: -76,
                  left: bust == AtPeekWho.selo ? 222 : 24,
                  alt: bust == AtPeekWho.hilo,
                ),
              Row(
                children: [
                  for (var i = 1; i <= 5; i++) ...[
                    if (i > 1) const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 74,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AtchaPressable(
                            key: ValueKey('monthly-heart-$i'),
                            onPressed: () => onChanged(i),
                            selected: chosen == i,
                            inMutuallyExclusiveGroup: true,
                            selectionHaptic: true,
                            semanticLabel: heartWords[i - 1],
                            excludeChildSemantics: true,
                            borderRadius: BorderRadius.circular(16),
                            minSize: const Size(0, 48),
                            builder: (context, state) => _Tile(
                              selected: chosen == i,
                              child: Center(
                                child: AnimatedDefaultTextStyle(
                                  duration: context.motion.durationSmall,
                                  curve: context.motion.curveExpressive,
                                  style: AtType.h3.copyWith(
                                    fontSize: chosen == i ? 26 : 22,
                                    height: 1.1,
                                    color: chosen == i ? at.ink : at.ivory2,
                                  ),
                                  child: Text('$i'),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                heartWords.first,
                style: AtType.cap.copyWith(color: at.ivory2),
              ),
              Text(
                heartWords.last,
                style: AtType.cap.copyWith(color: at.ivory2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A choice among a few options, one per row: the same felt as the tiles,
/// the chosen row lifted onto paper.
class ChoiceList extends StatelessWidget {
  const ChoiceList({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.bust = AtPeekWho.selo,
  });

  final List<String> options;
  final int? value;
  final ValueChanged<int> onChanged;
  final AtPeekWho bust;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final art = babRoomForArt(context);
    return Padding(
      padding: EdgeInsets.only(top: art ? 84 : 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (art)
            AtPeek(
              who: bust,
              size: 100,
              tilt: 4,
              top: -72,
              left: bust == AtPeekWho.selo ? 222 : 24,
              alt: bust == AtPeekWho.hilo,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, o) in options.indexed) ...[
                if (i > 0) const SizedBox(height: 12),
                AtchaPressable(
                  key: ValueKey('monthly-choice-$i'),
                  onPressed: () => onChanged(i),
                  selected: value == i,
                  inMutuallyExclusiveGroup: true,
                  selectionHaptic: true,
                  semanticLabel: o,
                  excludeChildSemantics: true,
                  borderRadius: BorderRadius.circular(16),
                  minSize: const Size(0, 56),
                  builder: (context, state) => _Tile(
                    selected: value == i,
                    height: 56,
                    pickedHeight: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          o,
                          style: AtType.lead.copyWith(
                            fontSize: 18,
                            height: 24 / 18,
                            color: value == i ? at.ink : at.ivory,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Ruled lines every 34 pt, as writing paper (`.ruled`).
class _RuledPainter extends CustomPainter {
  const _RuledPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = 41.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_RuledPainter old) => old.color != color;
}

/// Words on a sheet of paper: a sentence or two on ruled paper with a head
/// looking over its edge, or one big word on a taped paper with both of
/// them. The count only speaks near the limit. The [controller] belongs to
/// the caller, which keeps one per step.
class TextComposer extends StatelessWidget {
  const TextComposer({
    super.key,
    required this.item,
    required this.controller,
    this.hint,
    this.autofocus = false,
    this.bust = AtPeekWho.selo,
  });

  final ReviewItem item;
  final TextEditingController controller;
  final String? hint;
  final bool autofocus;
  final AtPeekWho bust;

  /// Appends a starter to what is written ("Bana çay yaptı, beni güldürdü").
  static void insert(
    TextEditingController controller,
    String text, {
    required int maxChars,
  }) {
    final current = controller.text.trim();
    final next = current.isEmpty ? text : '$current, ${text.toLowerCase()}';
    final capped = next.characters.take(maxChars).toString();
    controller
      ..text = capped
      ..selection = TextSelection.collapsed(offset: capped.length);
  }

  /// The size a single word is set at: big for a short one, smaller as it
  /// grows so it never leaves the paper.
  static double wordSize(int length) {
    if (length <= 9) return 54;
    if (length <= 14) return 44;
    if (length <= 22) return 34;
    return 26;
  }

  @override
  Widget build(BuildContext context) =>
      item.modality == ReviewModality.word ? _word(context) : _writing(context);

  Widget _count(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final count = value.text.characters.length;
          final near = count >= item.maxChars * 0.8;
          return AnimatedSize(
            duration: context.motion.durationSmall,
            child: near
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '$count / ${item.maxChars}',
                      textAlign: TextAlign.end,
                      style: AtType.cap.copyWith(color: context.at.ink3),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          );
        },
      );

  Widget _writing(BuildContext context) {
    final at = context.at;
    final field = TextStyle(
      fontFamily: 'Fraunces',
      fontWeight: FontWeight.w300,
      fontSize: 21,
      height: 34 / 21,
      color: at.ink,
    );
    final art = babRoomForArt(context);
    return Padding(
      padding: EdgeInsets.only(top: art ? 84 : 24),
      child: AtPaper(
        padding: EdgeInsets.zero,
        under: [
          if (art)
            AtPeek(
              who: bust,
              size: 100,
              tilt: 4,
              top: -72,
              left: bust == AtPeekWho.selo ? 222 : 24,
              alt: bust == AtPeekWho.hilo,
            ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 190),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RuledPainter(at.ink2.withValues(alpha: .22)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const ValueKey('monthly-input'),
                      controller: controller,
                      autofocus: autofocus,
                      minLines: 4,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      cursorColor: at.ink,
                      cursorHeight: 26,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(item.maxChars),
                      ],
                      style: field,
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: hint,
                        hintStyle: field.copyWith(
                          color: at.ink3,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    _count(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _word(BuildContext context) {
    final at = context.at;
    final art = babRoomForArt(context);
    return Padding(
      padding: EdgeInsets.only(top: art ? 96 : 24),
      child: LayoutBuilder(
        // The centred tape needs the paper's width.
        builder: (context, box) => AtPaper(
          width: box.maxWidth,
          padding: const EdgeInsets.fromLTRB(22, 34, 22, 34),
          tapes: const [AtTapeSpec.centre(AtHue.saffron)],
          under: [
            if (art) const AtPeek(size: 96, top: -68, left: 96, alt: true),
          ],
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final size = wordSize(controller.text.characters.length);
              final style = TextStyle(
                fontFamily: 'Fraunces',
                fontWeight: FontWeight.w300,
                fontStyle: FontStyle.italic,
                fontSize: size,
                height: (size + 4) / size,
                color: at.ink,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('monthly-input'),
                    controller: controller,
                    autofocus: autofocus,
                    maxLines: 2,
                    minLines: 1,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: at.ink,
                    cursorHeight: size * .85,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(item.maxChars),
                    ],
                    style: style,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: hint,
                      hintStyle: style.copyWith(
                        color: at.ink3,
                        fontSize: 34,
                        height: 38 / 34,
                      ),
                    ),
                  ),
                  _count(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// What a step's answer looks like once given: true when it counts as
/// answered (a heart, a choice, or a non-empty text).
bool hasAnswer(ReviewItem item, ReviewAnswer? a) => a != null && a.hasValue;
