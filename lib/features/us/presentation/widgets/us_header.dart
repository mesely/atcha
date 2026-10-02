import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/milestones.dart';
import '../us_format.dart';

/// Top of Biz: who this space belongs to, how long their story is, and the
/// next date on the horizon. Calm by design: one numeral, two quiet lines.
class UsHeader extends StatelessWidget {
  const UsHeader({
    super.key,
    required this.yourName,
    required this.clock,
    required this.onMarkPressed,
    this.partnerName,
    this.onAddMemory,
    this.onDatesPressed,
    this.upcoming,
  });

  final String yourName;
  final String? partnerName;
  final CoupleClock clock;
  final VoidCallback onMarkPressed;

  /// The "+" for a new memory.
  final VoidCallback? onAddMemory;

  /// Opens the important dates (the horizon line, or a quiet link).
  final VoidCallback? onDatesPressed;

  /// An important date coming up soon ("Doğum günü · 3 hafta sonra"); it
  /// takes the horizon line's place.
  final String? upcoming;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final partner = partnerName;
    final names = partner == null
        ? yourName
        : l10n.usCoupleNames(yourName, partner);
    final dayNumber = clock.dayNumber;
    final horizon = upcoming ?? horizonText(l10n, clock);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AtchaSpace.sm),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  names,
                  style: type.title.copyWith(color: colors.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            if (onAddMemory != null) ...[
              AtchaIconButton(
                icon: AtchaIcons.add,
                semanticLabel: l10n.usAddMemory,
                onPressed: onAddMemory,
              ),
              const SizedBox(width: AtchaSpace.xs),
            ],
            CoupleMark(
              yourName: yourName,
              partnerName: partnerName,
              onPressed: onMarkPressed,
            ),
          ],
        ),
        if (dayNumber != null) ...[
          const SizedBox(height: AtchaSpace.x3l),
          _DayCount(dayNumber: dayNumber),
          if (horizon != null) ...[
            const SizedBox(height: AtchaSpace.xl),
            Container(
              width: AtchaSpace.x2l,
              height: AtchaSpace.hairline,
              color: colors.borderStrong,
            ),
            const SizedBox(height: AtchaSpace.md),
            _HorizonLine(text: horizon, onPressed: onDatesPressed),
          ],
        ],
        if ((dayNumber == null || horizon == null) &&
            onDatesPressed != null) ...[
          SizedBox(height: dayNumber == null ? AtchaSpace.lg : AtchaSpace.xl),
          _HorizonLine(text: l10n.usDatesLink, onPressed: onDatesPressed),
        ],
      ],
    );
  }
}

class _DayCount extends StatelessWidget {
  const _DayCount({required this.dayNumber});

  final int dayNumber;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return Semantics(
      label: l10n.usDaysTogetherSemantics(dayNumber),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The one thing that should register in under a second. It
          // scales down rather than overflow a narrow screen.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '$dayNumber',
              style: type.heroNumeral.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.heroNumeralScaler(context),
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Eyebrow(
            l10n.usDaysTogetherLabel(dayNumber),
            color: colors.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// The quiet line under the day count; with [onPressed] it opens the
/// important dates.
class _HorizonLine extends StatelessWidget {
  const _HorizonLine({required this.text, this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = context.type.body.copyWith(color: colors.textSecondary);
    if (onPressed == null) return Text(text, style: style);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: text,
      semanticHint: context.l10n.usDatesLink,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.smAll,
      builder: (context, state) => Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                text,
                style: style.copyWith(
                  color: state.highlighted ? colors.textPrimary : null,
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.xs),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
