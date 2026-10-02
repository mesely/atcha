import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'atcha_button.dart';
import 'overlays.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// Opens the date wheel in an ATCHA sheet; resolves to the chosen day (or
/// null when dismissed). The platform wheel is the familiar way to pick a
/// date (Jakob's law); its type, colors and selection band are ours.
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

/// The body of the date sheet: the wheel on a soft ivory band (not the
/// platform's grey one) and a done action.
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

  /// Height of the wheel: five rows.
  static const double wheelHeight = 216;

  /// Height of one row (and of the selection band).
  static const double rowHeight = 40;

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
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Our selection band: a faint ivory lens with hairlines.
              Container(
                height: AtchaDateSheet.rowHeight,
                decoration: BoxDecoration(
                  color: colors.textPrimary.withValues(alpha: 0.07),
                  borderRadius: AtchaRadius.smAll,
                  border: Border.all(color: colors.glassBorder),
                ),
              ),
              CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Brightness.dark,
                  primaryColor: colors.rose,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: type.title3.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _selected,
                  minimumDate: _min,
                  maximumDate: _max,
                  itemExtent: AtchaDateSheet.rowHeight,
                  dateOrder: DatePickerDateOrder.dmy,
                  backgroundColor: Colors.transparent,
                  // No platform band: ours sits beneath the wheel.
                  selectionOverlayBuilder: (
                    context, {
                    required columnCount,
                    required selectedIndex,
                  }) => null,
                  onDateTimeChanged: (d) => _selected = _clamp(d),
                ),
              ),
            ],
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
/// date sheet. [value] is already formatted for the locale. Paper-aware.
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
    final ink = context.ink;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$label, $value',
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: state.highlighted ? 0.1 : 0.065),
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(
            color: context.onPaper
                ? colors.paperBorder.withValues(alpha: 0.14)
                : colors.glassBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(
              AtchaIcons.calendar,
              size: AtchaIcons.scaled(context, AtchaIcons.size),
              color: context.inkSecondary,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: type.caption.copyWith(color: context.inkTertiary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(value, style: type.body.copyWith(color: ink)),
                ],
              ),
            ),
            Icon(
              AtchaIcons.expand,
              size: AtchaIcons.scaled(context, 16),
              color: context.inkTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
