import 'package:flutter/material.dart';

import '../../core/text/tr_case.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'pressable.dart';
import 'surfaces.dart';

export 'surfaces.dart' show HeroScope;

/// Small uppercase register label: `BUGÜN · DERİN`. Use sparingly: most
/// sections want a typographic header (`SectionHeader`), not an overline.
///
/// Always uppercased with Turkish rules. Pass the parts in natural case.
/// Paper-aware.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color, this.accentDot = false});

  /// Joins [parts] with a middle dot.
  Eyebrow.parts(
    List<String> parts, {
    super.key,
    this.color,
    this.accentDot = false,
  }) : text = parts.join('  ·  ');

  final String text;
  final Color? color;

  /// A small rose dot before the label, for the one peak on a screen.
  final bool accentDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = Text(
      localUpper(context, text),
      style: context.type.overline.copyWith(
        color: color ?? context.inkTertiary,
      ),
    );
    if (!accentDot) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: context.onPaper
                ? colors.accentOnInverse
                : colors.accentPrimary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(child: label),
      ],
    );
  }
}

/// A functional surface (type 3): a flat tonal block on the canvas, no edge,
/// no gradient, no glass. For forms, settings, metadata and anything that
/// needs a ground but not a performance. Use it sparingly: most content
/// belongs directly on the canvas (type 1), separated by space and rules.
class AtchaCard extends StatelessWidget {
  const AtchaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtchaSpace.xl),
    this.radius = AtchaRadius.mdAll,
    this.onPressed,
    this.semanticLabel,
    this.semanticHint,
    this.hue,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  /// Makes the whole card a single tap target. Its content stays readable
  /// by screen readers; [semanticLabel] / [semanticHint] describe the tap.
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? semanticHint;

  /// Washes the surface with a semantic hue (a section's identity).
  final AtchaHue? hue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget card(bool highlighted) => AnimatedContainer(
      duration: context.motion.fast,
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: hue != null
            ? Color.lerp(
                colors.hue(hue!).tint,
                colors.textPrimary,
                highlighted ? 0.06 : 0,
              )
            : context.veil(highlighted ? 0.1 : 0.065),
      ),
      child: child,
    );
    if (onPressed == null) return card(false);
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: radius,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => card(state.highlighted),
    );
  }
}

/// A one-pixel rule on the canvas: the quiet separator that replaces a card
/// border between rows of a list or sections of a screen.
class CanvasRule extends StatelessWidget {
  const CanvasRule({super.key, this.indent = 0, this.endIndent = 0});

  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: context.hairline),
    ),
  );
}

/// The paper hero: the reveal-ready card, the hero of a game intro. A
/// [PaperCard]; descendants are on paper ([HeroScope.isInverse]).
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtchaSpace.xl),
    this.onPressed,
    this.semanticLabel,
    this.semanticHint,
    this.stack = 0,
    this.tilt = 0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Makes the whole card a single tap target (see [AtchaCard.onPressed]).
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? semanticHint;

  /// Sheets peeking out beneath (see [PaperCard.stack]).
  final int stack;

  /// See [PaperCard.tilt].
  final double tilt;

  @override
  Widget build(BuildContext context) => PaperCard(
    padding: padding,
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticHint: semanticHint,
    stack: stack,
    tilt: tilt,
    child: child,
  );
}

/// The short rose rule that marks a screen's emotional peak (the
/// reveal-ready card). At most one per screen. Deep rose on paper.
class AccentRule extends StatelessWidget {
  const AccentRule({super.key});

  static const double width = AtchaSpace.x3l;
  static const double thickness = 2;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      height: thickness,
      width: width,
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.pillAll,
        color: context.onPaper
            ? context.colors.accentOnInverse
            : context.colors.accentPrimary,
      ),
    ),
  );
}

/// Eyebrow → prompt → optional body → optional footer action.
///
/// The card grammar for questions and game items. Default: a quiet wine
/// card ([AtchaCard]). [inverse] puts it on paper as the reveal-ready
/// hero: a [PaperCard] with one sheet stacked beneath (two answers sealed
/// inside). New screens should compose [PaperCard] directly.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.eyebrow,
    required this.prompt,
    this.body,
    this.footer,
    this.inverse = false,
    this.hero = true,
    this.accentHairline = false,
    this.onPressed,
    this.semanticLabel,
    this.semanticHint,
  });

  /// Eyebrow parts in natural case, e.g. `['Bugün', 'Derin']`.
  final List<String> eyebrow;
  final String prompt;
  final Widget? body;
  final Widget? footer;

  /// On paper (the reveal-ready hero).
  final bool inverse;

  /// The large prompt (Today hero) instead of [AtchaType.title2].
  final bool hero;

  /// Hero prompt size per dp of measure: 30 at the standard phone's
  /// 297 dp measure, easing toward 24 on compact phones.
  static const double _heroSizePerWidth = 0.101;

  /// The reveal-ready rose rule under the prompt (the screen's one accent
  /// element).
  final bool accentHairline;

  /// Makes the whole card one tap target (e.g. Today's closed day opens the
  /// answers). Leave null when the card has its own [footer] action.
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? semanticHint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final promptColor = inverse ? colors.onPaper : colors.textPrimary;
    final promptStyle = type.title2.copyWith(color: promptColor);

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow.parts(
          eyebrow,
          color: inverse ? colors.onPaperTertiary : colors.textTertiary,
        ),
        const SizedBox(height: AtchaSpace.md),
        Semantics(
          header: true,
          child: hero
              ? LayoutBuilder(
                  // The hero size follows the measure, so a question stays
                  // at three or four lines on every phone.
                  builder: (context, constraints) {
                    final size = (constraints.maxWidth * _heroSizePerWidth)
                        .clamp(type.title2.fontSize!, type.title1.fontSize!);
                    return Text(
                      prompt,
                      style: promptStyle.copyWith(
                        fontSize: size,
                        height: 1.2,
                        letterSpacing: -size * 0.018,
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    );
                  },
                )
              : Text(
                  prompt,
                  style: promptStyle,
                  textScaler: AtchaType.displayScaler(context),
                ),
        ),
        if (body != null) ...[const SizedBox(height: AtchaSpace.xl), body!],
        if (accentHairline) ...[
          const SizedBox(height: AtchaSpace.x2l),
          const AccentRule(),
        ],
        if (footer != null) ...[
          const SizedBox(height: AtchaSpace.x2l),
          footer!,
        ],
      ],
    );

    if (inverse) {
      return HeroCard(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        semanticHint: semanticHint,
        stack: 1,
        child: column,
      );
    }
    return AtchaCard(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      child: column,
    );
  }
}
