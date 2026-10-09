import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../memories/data/photo_picker.dart';
import '../../../memories/presentation/widgets/memory_photos.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import '../ideas/date_ideas_controller.dart';

/// Opens the plan editor for [idea] (saving it on the way). Returns the
/// saved plan, or null when closed without saving.
Future<DatePlan?> showPlanEditor(
  BuildContext context, {
  required DateIdea idea,
  DatePlan? plan,
}) => showAtchaBottomSheet<DatePlan>(
  context,
  title: context.l10n.planEditTitle,
  builder: (context) => PlanEditor(idea: idea, plan: plan),
);

/// "Our plan" in three optional parts — when, where, a photo — and one save.
/// Never a form you must finish: every part can stay empty.
class PlanEditor extends ConsumerStatefulWidget {
  const PlanEditor({super.key, required this.idea, this.plan});

  final DateIdea idea;
  final DatePlan? plan;

  @override
  ConsumerState<PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends ConsumerState<PlanEditor> {
  late PlanDraft _draft = PlanDraft.of(widget.plan);
  late final _venue = TextEditingController(text: widget.plan?.venue ?? '');
  Uint8List? _newPhoto;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _venue.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showAtchaDatePicker(
      context,
      title: l10n.planDatePickerTitle,
      first: today,
      last: DateTime(today.year + 5, today.month, today.day),
      initial: _draft.date ?? today.add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    setState(() => _draft = _draft.copyWith(when: PlanWhen.date, date: picked));
  }

  void _choose(PlanWhen? when) {
    if (when == PlanWhen.date) {
      _pickDay();
      return;
    }
    setState(
      () => _draft = when == null
          ? _draft.copyWith(clearWhen: true)
          : PlanDraft(
              venue: _draft.venue,
              when: when,
              photoPath: _draft.photoPath,
              remind: _draft.remind,
            ),
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ref.read(photoPickerProvider).pick(limit: 1);
      if (picked.isEmpty || !mounted) return;
      setState(() => _newPhoto = picked.first);
    } on PhotoPermissionDenied {
      if (mounted) setState(() => _error = context.l10n.memoryPhotoPermission);
    }
  }

  void _removePhoto() => setState(() {
    _newPhoto = null;
    _draft = _draft.copyWith(clearPhoto: true);
  });

  Future<void> _save() async {
    if (_draft.incomplete) {
      await _pickDay();
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final plan = await ref
          .read(dateIdeasProvider.notifier)
          .savePlan(
            widget.idea.id,
            _draft.copyWith(
              venue: _venue.text,
              clearVenue: _venue.text.trim().isEmpty,
            ),
            newPhoto: _newPhoto,
          );
      if (mounted) Navigator.of(context).pop(plan);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = mapError(e).message(context.l10n);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final when = _draft.when;
    final hasPhoto = _newPhoto != null || _draft.photoPath != null;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localized(context, widget.idea.title),
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.planEditLead,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          _Label(l10n.planWhenLabel),
          const SizedBox(height: AtchaSpace.sm),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              AtchaChip(
                label: when == PlanWhen.date && _draft.date != null
                    ? planDayLabel(context, _draft.date!)
                    : l10n.planWhenDate,
                icon: AtchaIcons.calendar,
                selected: when == PlanWhen.date,
                onPressed: () => _choose(PlanWhen.date),
              ),
              for (final w in const [
                PlanWhen.thisWeek,
                PlanWhen.thisWeekend,
                PlanWhen.nextWeek,
              ])
                AtchaChip(
                  label: planWhenName(l10n, w),
                  selected: when == w,
                  onPressed: () => _choose(when == w ? null : w),
                ),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          if (when == PlanWhen.date)
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.planRemindLabel,
                    style: type.subhead.copyWith(color: colors.textPrimary),
                  ),
                ),
                AtchaSwitch(
                  value: _draft.remind,
                  semanticLabel: l10n.planRemindLabel,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(remind: v)),
                ),
              ],
            )
          else if (when != null)
            Text(
              l10n.planBroadNote,
              style: type.footnote.copyWith(color: colors.textTertiary),
            ),
          const SizedBox(height: AtchaSpace.xl),
          _Label(l10n.planVenueLabel),
          const SizedBox(height: AtchaSpace.sm),
          AtchaTextField(
            controller: _venue,
            hint: l10n.planVenueHint,
            leading: AtchaIcons.location,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AtchaSpace.xl),
          _Label(l10n.planPhotoLabel),
          const SizedBox(height: AtchaSpace.sm),
          if (hasPhoto)
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: _newPhoto != null
                      ? MediaTile(
                          semanticLabel: l10n.planPhotoSemantics,
                          image: ResizeImage(
                            MemoryImage(_newPhoto!),
                            width: 320,
                            policy: ResizeImagePolicy.fit,
                          ),
                        )
                      : StoredPhoto(
                          path: _draft.photoPath!,
                          semanticLabel: l10n.planPhotoSemantics,
                        ),
                ),
                const SizedBox(width: AtchaSpace.lg),
                AtchaButton.tertiary(
                  label: l10n.planPhotoReplace,
                  compact: true,
                  onPressed: _saving ? null : _pickPhoto,
                ),
                AtchaButton.tertiary(
                  label: l10n.planPhotoRemove,
                  compact: true,
                  onPressed: _saving ? null : _removePhoto,
                ),
              ],
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AtchaButton.secondary(
                label: l10n.planPhotoAdd,
                icon: AtchaIcons.addPhoto,
                compact: true,
                expand: false,
                onPressed: _saving ? null : _pickPhoto,
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: AtchaSpace.lg),
            ErrorState(compact: true, message: _error!, onRetry: null),
          ],
          const SizedBox(height: AtchaSpace.x2l),
          AtchaButton.primary(
            label: l10n.planSave,
            icon: AtchaIcons.check,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.type.footnote.copyWith(
        color: context.colors.textTertiary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

String planWhenName(AppLocalizations l10n, PlanWhen when) => switch (when) {
  PlanWhen.date => l10n.planWhenDate,
  PlanWhen.thisWeek => l10n.planWhenThisWeek,
  PlanWhen.thisWeekend => l10n.planWhenThisWeekend,
  PlanWhen.nextWeek => l10n.planWhenNextWeek,
};

/// "10 Ekim Cumartesi".
String planDayLabel(BuildContext context, DateTime day) =>
    DateFormat.MMMMEEEEd(Localizations.localeOf(context).toString())
        .format(day);

/// The plan's time in words: the exact day, or the broad choice with the
/// days it meant ("Bu hafta sonu · 10–11 Eki"). Null when undecided.
String? planWhenLine(BuildContext context, DatePlan plan) {
  final l10n = context.l10n;
  final when = plan.when;
  if (when == null) return null;
  if (when == PlanWhen.date) {
    return plan.date == null ? null : planDayLabel(context, plan.date!);
  }
  final start = plan.windowStart;
  final end = plan.windowEnd;
  final name = planWhenName(l10n, when);
  if (start == null || end == null) return name;
  final locale = Localizations.localeOf(context).toString();
  final range = start.month == end.month
      ? (start.day == end.day
            ? DateFormat.MMMd(locale).format(start)
            : '${start.day}–${DateFormat.MMMd(locale).format(end)}')
      : '${DateFormat.MMMd(locale).format(start)} – '
            '${DateFormat.MMMd(locale).format(end)}';
  return '$name · $range';
}
