import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../couple/domain/connected_moment_rule.dart';

/// The relationship start date as a recessed field on the paper: the chosen
/// date (or an invitation to choose) and a calendar at its end; once there is
/// one, how many days that makes in the serif under it, the first small
/// reward of onboarding.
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
    final at = context.at;
    final date = value;
    final valueText = date == null
        ? l10n.onboardingDatePlaceholder
        : l10n.onboardingDateValue(date);
    final count = date == null ? null : daysTogether(date, today);
    final days = count == null ? null : l10n.onboardingDaysTogether(count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AtchaPressable(
          onPressed: onPressed,
          borderRadius: BorderRadius.circular(14),
          semanticLabel: [
            l10n.onboardingDateLabel,
            valueText,
            ?days,
          ].join(', '),
          excludeChildSemantics: true,
          pressScale: 0.99,
          focusRingColor: at.ink,
          builder: (context, state) => Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: at.ink.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    valueText,
                    style: AtType.body.copyWith(
                      color: date == null ? at.ink3 : at.ink,
                      fontWeight: date == null
                          ? FontWeight.w400
                          : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                AtIcon(AtIcons.calendar, size: 20, color: at.ink2),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.curve,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: count == null ? 0 : 16),
            child: count == null
                ? const SizedBox(width: double.infinity)
                : Text(
                    l10n.connectedDaysTogether(count),
                    style: AtType.h3.copyWith(color: at.ink),
                  ),
          ),
        ),
      ],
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
