import 'package:flutter/cupertino.dart';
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

/// Opens the date wheel in an ATCHA sheet. The platform wheel is the
/// familiar way to pick a past date (Jakob's law); only its type is ours.
Future<DateTime?> pickStartDate(
  BuildContext context, {
  required DateTime? initial,
  required DateTime today,
}) => showAtchaBottomSheet<DateTime>(
  context,
  title: context.l10n.onboardingDateSheetTitle,
  builder: (context) => StartDateSheet(initial: initial, today: today),
);

/// Earliest start date the server accepts (`complete_onboarding`).
final earliestStartDate = DateTime(1940);

class StartDateSheet extends StatefulWidget {
  const StartDateSheet({super.key, required this.initial, required this.today});

  final DateTime? initial;
  final DateTime today;

  /// Height of the wheel: five rows of the default item extent.
  static const double wheelHeight = 216;

  @override
  State<StartDateSheet> createState() => _StartDateSheetState();
}

class _StartDateSheetState extends State<StartDateSheet> {
  late final DateTime _max = DateUtils.dateOnly(widget.today);
  late DateTime _selected = _clamp(widget.initial ?? _max);

  DateTime _clamp(DateTime d) {
    final day = DateUtils.dateOnly(d);
    if (day.isAfter(_max)) return _max;
    if (day.isBefore(earliestStartDate)) return earliestStartDate;
    return day;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: StartDateSheet.wheelHeight,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              brightness: colors.brightness,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: type.title.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: _selected,
              minimumDate: earliestStartDate,
              maximumDate: _max,
              dateOrder: DatePickerDateOrder.dmy,
              onDateTimeChanged: (d) => _selected = _clamp(d),
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaButton.primary(
          label: context.l10n.commonDone,
          onPressed: () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}
