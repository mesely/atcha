import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'atcha_button.dart';
import 'overlays.dart';
import 'pressable.dart';

/// Opens the date wheel in an ATCHA sheet; resolves to the chosen day (or
/// null when dismissed). The platform wheel is the familiar way to pick a
/// date (Jakob's law); only its type is ours.
Future<DateTime?> showAtchaDatePicker(
  BuildContext context, {
  required String title,
  required DateTime first,
  required DateTime last,
  DateTime? initial,
}) => showAtchaBottomSheet<DateTime>(
  context,
  title: title,
  builder: (context) =>
      AtchaDateSheet(initial: initial, first: first, last: last),
);

class AtchaDateSheet extends StatefulWidget {
  const AtchaDateSheet({
    super.key,
    required this.first,
    required this.last,
    this.initial,
  });

  final DateTime? initial;
  final DateTime first;
  final DateTime last;

  /// Height of the wheel: five rows of the default item extent.
  static const double wheelHeight = 216;

  @override
  State<AtchaDateSheet> createState() => _AtchaDateSheetState();
}

class _AtchaDateSheetState extends State<AtchaDateSheet> {
  late final DateTime _min = DateUtils.dateOnly(widget.first);
  late final DateTime _max = DateUtils.dateOnly(widget.last);
  late DateTime _selected = _clamp(widget.initial ?? _max);

  DateTime _clamp(DateTime d) {
    final day = DateUtils.dateOnly(d);
    if (day.isAfter(_max)) return _max;
    if (day.isBefore(_min)) return _min;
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
          height: AtchaDateSheet.wheelHeight,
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
              minimumDate: _min,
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

/// A date shown as a tappable field (label above the value) that opens a
/// date sheet. [value] is already formatted for the locale.
class AtchaDateField extends StatelessWidget {
  const AtchaDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$label, $value',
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
                    label,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                  const SizedBox(height: AtchaSpace.xs / 2),
                  Text(
                    value,
                    style: type.body.copyWith(color: colors.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
