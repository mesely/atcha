import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../couple/domain/connected_moment_rule.dart';

/// The relationship start date as an ivory paper card: label, the chosen
/// date and, once there is one, how many days that makes in a large
/// numeral, the first small reward of onboarding.
class StartDateField extends StatelessWidget {
  const StartDateField({
    super.key,
    required this.value,
    required this.today,
    required this.onPressed,
  });

  final DateTime? value;
  final DateTime today;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = value;
    final valueText = date == null
        ? l10n.onboardingDatePlaceholder
        : l10n.onboardingDateValue(date);
    final count = date == null ? null : daysTogether(date, today);
    final days = count == null ? null : l10n.onboardingDaysTogether(count);

    return PaperCard(
      onPressed: onPressed,
      tilt: -0.008,
      semanticLabel: [l10n.onboardingDateLabel, valueText, ?days].join(', '),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.lg,
      ),
      child: ExcludeSemantics(
        child: Builder(
          builder: (context) {
            final type = context.type;
            final ink = context.ink;
            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.onboardingDateLabel,
                        style: type.caption.copyWith(
                          color: context.inkTertiary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        valueText,
                        style: type.headline.copyWith(
                          color: date == null ? context.inkSecondary : ink,
                        ),
                      ),
                      if (date == null) ...[
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          l10n.onboardingDateEmpty,
                          style: type.footnote.copyWith(
                            color: context.inkTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                if (days != null)
                  Text(
                    days,
                    style: type
                        .tabular(type.title2)
                        .copyWith(color: context.colors.roseDeep),
                  )
                else
                  Container(
                    width: AtchaSpace.minTarget,
                    height: AtchaSpace.minTarget,
                    decoration: BoxDecoration(
                      color: ink.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      AtchaIcons.anniversary,
                      size: AtchaIcons.scaled(context, AtchaIcons.size),
                      color: ink,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Opens the date wheel for the relationship start: any day from 1940 up
/// to today.
Future<DateTime?> pickStartDate(
  BuildContext context, {
  required DateTime? initial,
  required DateTime today,
}) => showAtchaDatePicker(
  context,
  title: context.l10n.onboardingDateSheetTitle,
  initial: initial,
  first: earliestStartDate,
  last: today,
);

/// Earliest start date the server accepts (`complete_onboarding`).
final earliestStartDate = DateTime(1940);
