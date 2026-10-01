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
  });

  final String yourName;
  final String? partnerName;
  final CoupleClock clock;
  final VoidCallback onMarkPressed;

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
    final horizon = horizonText(l10n, clock);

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
            Text(
              horizon,
              style: type.body.copyWith(color: colors.textSecondary),
            ),
          ],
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
