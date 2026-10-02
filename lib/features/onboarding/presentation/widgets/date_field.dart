import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../couple/domain/connected_moment_rule.dart';

/// The relationship start date as a tappable field: label, chosen date, and
/// how many days that makes, the first small reward of onboarding.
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
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final date = value;
    final valueText = date == null
        ? l10n.onboardingDatePlaceholder
        : l10n.onboardingDateValue(date);
    final days = date == null
        ? null
        : l10n.onboardingDaysTogether(daysTogether(date, today));

    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [l10n.onboardingDateLabel, valueText, ?days].join(', '),
      excludeChildSemantics: true,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: state.highlighted
              ? Color.alphaBlend(colors.pressOverlay, colors.surfaceSecondary)
              : colors.surfaceSecondary,
          borderRadius: AtchaRadius.mdAll,
        ),
        child: Row(
          children: [
            Icon(
              AtchaIcons.calendar,
              size: AtchaIcons.scaled(context, AtchaIcons.size),
              color: colors.textSecondary,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.onboardingDateLabel,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                  const SizedBox(height: AtchaSpace.xs / 2),
                  Text(
                    valueText,
                    style: type.body.copyWith(
                      color: date == null
                          ? colors.textTertiary
                          : colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (days != null) ...[
              const SizedBox(width: AtchaSpace.md),
              Text(
                days,
                style: type
                    .tabular(type.quote)
                    .copyWith(color: colors.textPrimary),
              ),
            ],
          ],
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
