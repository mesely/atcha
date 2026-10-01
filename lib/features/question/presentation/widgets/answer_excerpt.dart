import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Who an answer belongs to: the person's mark and name as an eyebrow. The
/// same header `AnswerQuote` and `LockedAnswer` use, so a collapsed answer
/// lines up with the pair it belongs to.
class AnswerHeader extends StatelessWidget {
  const AnswerHeader({super.key, required this.side});

  final AnswerSide side;

  @override
  Widget build(BuildContext context) {
    final inverse = HeroScope.isInverse(context);
    return Row(
      children: [
        AtchaAvatar(
          name: side.name,
          role: side.role,
          image: side.image,
          size: AtchaIcons.scaled(context, AtchaSpace.xl),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: Eyebrow(
            side.name,
            color: inverse ? context.colors.textOnInverseSecondary : null,
          ),
        ),
      ],
    );
  }
}

/// An answer shown collapsed: the header and the first [maxLines] of the
/// quote. Used where the full pull-quote would crowd the screen (Today's
/// card, the locked state).
class AnswerExcerpt extends StatelessWidget {
  const AnswerExcerpt({
    super.key,
    required this.side,
    required this.text,
    this.maxLines = 2,
    this.trailing,
  });

  final AnswerSide side;
  final String text;
  final int maxLines;

  /// A quiet action at the header's end (e.g. "Düzenle").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final header = AnswerHeader(side: side);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailing == null)
          header
        else
          Row(
            children: [
              Expanded(child: header),
              trailing!,
            ],
          ),
        SizedBox(height: trailing == null ? AtchaSpace.md : AtchaSpace.xs),
        Semantics(
          label: side.name,
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: context.type.quote.copyWith(
              color: HeroScope.isInverse(context)
                  ? colors.textOnInverse
                  : colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// You and your partner, collapsed: your excerpt, then your partner's,
/// indented — the pair's grouping by position, at a glance.
class AnswerExcerptPair extends StatelessWidget {
  const AnswerExcerptPair({
    super.key,
    required this.you,
    required this.yourText,
    required this.partner,
    required this.partnerText,
    this.maxLines = 2,
  });

  final AnswerSide you;
  final String yourText;
  final AnswerSide partner;
  final String partnerText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnswerExcerpt(side: you, text: yourText, maxLines: maxLines),
        const SizedBox(height: AtchaSpace.xl),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AtchaSpace.x3l),
          child: AnswerExcerpt(
            side: partner,
            text: partnerText,
            maxLines: maxLines,
          ),
        ),
      ],
    );
  }
}
