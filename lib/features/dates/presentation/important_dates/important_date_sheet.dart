import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/session_controller.dart';
import '../../data/important_dates_repository.dart';
import '../../domain/important_date.dart';
import '../widgets/date_bits.dart';
import 'date_widgets.dart';

/// Add or edit one date on a paper sheet: its name, the kind as object tiles,
/// the day, whether it comes back every year. Pops `true` when something
/// changed.
class ImportantDateSheet extends ConsumerStatefulWidget {
  const ImportantDateSheet({super.key, this.existing});

  final ImportantDate? existing;

  @override
  ConsumerState<ImportantDateSheet> createState() => _ImportantDateSheetState();
}

class _ImportantDateSheetState extends ConsumerState<ImportantDateSheet> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late ImportantDateDraft _draft;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _draft =
        widget.existing?.toDraft() ??
        ImportantDateDraft(
          title: '',
          date: DateTime(now.year, now.month, now.day),
        );
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = mapError(e).message(context.l10n);
        });
      }
    }
  }

  Future<void> _save() {
    final repo = ref.read(importantDatesRepositoryProvider);
    final existing = widget.existing;
    return _run(() async {
      if (existing != null) {
        await repo.update(existing.id, _draft);
      } else {
        final couple = (await ref.read(sessionProvider.future))?.couple?.id;
        if (couple == null) throw const BackendFailure(BackendCode.notFound);
        await repo.create(_draft, coupleId: couple);
      }
    });
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.datesDeleteTitle,
      message: l10n.datesDeleteBody,
      confirmLabel: l10n.datesDeleteConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(
      () => ref
          .read(importantDatesRepositoryProvider)
          .delete(widget.existing!.id),
    );
  }

  void _kind(DateKind k) => setState(
    () => _draft = _draft.copyWith(
      kind: k,
      // Birthdays and anniversaries come back every year.
      recurring: k == DateKind.custom ? _draft.recurring : true,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ref.read(clockProvider)();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.existing == null ? l10n.datesSheetNew : l10n.datesSheetEdit,
            style: AtType.lead.copyWith(
              fontSize: 28,
              height: 33 / 28,
              color: at.ink,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 18),
        PaperLabel(l10n.datesFieldTitle),
        const SizedBox(height: 8),
        AtField(
          controller: _title,
          hint: l10n.datesTitleHint,
          maxLength: ImportantDateRules.titleMax,
          textCapitalization: TextCapitalization.sentences,
          error: _error,
          semanticLabel: l10n.datesFieldTitle,
          onChanged: (v) => setState(() => _draft = _draft.copyWith(title: v)),
        ),
        const SizedBox(height: 18),
        PaperLabel(l10n.datesFieldKind),
        const SizedBox(height: 8),
        // Large text: one kind per row, object beside the word.
        if (MediaQuery.textScalerOf(context).scale(13) > 19.5)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, k) in DateKind.values.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                KindTile(
                  kind: k,
                  horizontal: true,
                  selected: _draft.kind == k,
                  onPressed: _busy ? null : () => _kind(k),
                ),
              ],
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, k) in DateKind.values.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: KindTile(
                    kind: k,
                    selected: _draft.kind == k,
                    onPressed: _busy ? null : () => _kind(k),
                  ),
                ),
              ],
            ],
          ),
        const SizedBox(height: 18),
        PaperLabel(l10n.datesFieldDate),
        const SizedBox(height: 8),
        _DateField(
          label: l10n.datesFieldDate,
          value: DateFormat.yMMMMd(locale).format(_draft.date),
          onPressed: _busy
              ? null
              : () async {
                  final picked = await showAtchaDatePicker(
                    context,
                    title: l10n.datesFieldDate,
                    initial: _draft.date,
                    first: ImportantDateRules.earliest,
                    last: DateTime(today.year + 5, 12, 31),
                  );
                  if (picked != null) {
                    setState(() => _draft = _draft.copyWith(date: picked));
                  }
                },
        ),
        const SizedBox(height: 6),
        PaperSwitchRow(
          title: l10n.datesRecurring,
          subtitle: l10n.datesRecurringHint,
          value: _draft.recurring,
          hue: AtHue.nar,
          onChanged: _busy
              ? null
              : (v) => setState(() => _draft = _draft.copyWith(recurring: v)),
        ),
        const SizedBox(height: 16),
        AtButton(
          label: l10n.commonSave,
          onPressed: _draft.isValid && !_busy ? _save : null,
        ),
        if (widget.existing != null)
          AtLink(
            l10n.datesDeleteConfirm,
            onPaper: true,
            onPressed: _busy ? null : _delete,
          ),
      ],
    );
  }
}

/// The day of the sheet: a recessed field that opens the date picker.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$label, $value',
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(14),
      focusRingColor: at.ink,
      scaleOnPress: false,
      builder: (context, state) => Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: at.ink.withValues(alpha: state.pressed ? .1 : .06),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              AtIcon(AtIcons.calendar, size: 20, color: at.ink2),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  style: AtType.body.copyWith(
                    color: at.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AtIcon(AtIcons.chevD, size: 18, color: at.ink3),
            ],
          ),
        ),
      ),
    );
  }
}
