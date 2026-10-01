import 'package:flutter/material.dart';

import '../../core/text/tr_case.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'pressable.dart';

/// Small uppercase register label: `BUGÜN · DERİN`.
///
/// Always uppercased with Turkish rules. Pass the parts in natural case.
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

  /// A small accent dot before the label, for the one peak on a screen.
  final bool accentDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = Text(
      trUpper(text),
      style: context.type.eyebrow.copyWith(color: color ?? colors.textTertiary),
    );
    if (!accentDot) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: colors.accentPrimary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(child: label),
      ],
    );
  }
}

/// Quiet card: `surface.primary` with a hairline, never a shadow.
class AtchaCard extends StatelessWidget {
  const AtchaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtchaSpace.xl),
    this.radius = AtchaRadius.lgAll,
    this.onPressed,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;

  /// Makes the whole card a single tap target.
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget card(Color fill) => AnimatedContainer(
      duration: context.motion.fast,
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: colors.borderSubtle),
      ),
      child: child,
    );
    if (onPressed == null) return card(colors.surfacePrimary);
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: radius,
      semanticLabel: semanticLabel,
      builder: (context, state) => card(
        state.highlighted
            ? Color.alphaBlend(colors.pressOverlay, colors.surfacePrimary)
            : colors.surfacePrimary,
      ),
    );
  }
}

/// The single inverse surface on a screen: the reveal-ready card, a hero.
///
/// Descendants can ask [HeroScope.isInverse] to flip their palette.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AtchaSpace.xl),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return HeroScope(
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: context.colors.surfaceInverse,
          borderRadius: AtchaRadius.lgAll,
        ),
        child: child,
      ),
    );
  }
}

/// Marks a subtree as sitting on the inverse surface.
class HeroScope extends InheritedWidget {
  const HeroScope({super.key, required super.child});

  static bool isInverse(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeroScope>() != null;

  @override
  bool updateShouldNotify(HeroScope oldWidget) => false;
}

/// Eyebrow → serif prompt → optional body → optional footer action.
///
/// The one card grammar every question and game item uses. [inverse] turns it
/// into the reveal-ready hero.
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
  });

  /// Eyebrow parts in natural case, e.g. `['Bugün', 'Derin']`.
  final List<String> eyebrow;
  final String prompt;
  final Widget? body;
  final Widget? footer;
  final bool inverse;

  /// Display size (Today hero) instead of headline size (lists, games).
  final bool hero;

  /// 40 dp display at the standard phone's 297 dp text measure.
  static const double _heroSizePerWidth = 0.135;

  /// The reveal-ready oxblood hairline under the prompt (the screen's one
  /// accent element).
  final bool accentHairline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final onInverse = inverse;
    final promptStyle = (hero ? type.display : type.headline).copyWith(
      color: onInverse ? colors.textOnInverse : colors.textPrimary,
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow.parts(
          eyebrow,
          color: onInverse ? colors.textOnInverseSecondary : null,
        ),
        const SizedBox(height: AtchaSpace.lg),
        Semantics(
          header: true,
          child: hero
              ? LayoutBuilder(
                  // The hero size follows the measure: 40 on a standard
                  // phone, easing toward 30 on compact ones, so a question
                  // stays at three or four lines instead of five.
                  builder: (context, constraints) {
                    final size = (constraints.maxWidth * _heroSizePerWidth)
                        .clamp(type.headline.fontSize!, type.display.fontSize!);
                    return Text(
                      prompt,
                      style: promptStyle.copyWith(
                        fontSize: size,
                        letterSpacing: -size * 0.015,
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
          Container(
            height: 1.5,
            width: AtchaSpace.x3l,
            color: colors.accentPrimary,
          ),
        ],
        if (footer != null) ...[
          const SizedBox(height: AtchaSpace.x2l),
          footer!,
        ],
      ],
    );

    if (inverse) {
      return HeroCard(child: column);
    }
    return AtchaCard(child: column);
  }
}
