import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../memories/data/photo_picker.dart';
import '../../../memories/presentation/widgets/memory_photos.dart';
import '../../../play/presentation/hub/paper_bits.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import '../ideas/date_ideas_controller.dart';
import '../widgets/date_bits.dart';

/// Opens the plan editor for [idea] (saving it on the way) on a paper sheet.
/// Returns the saved plan, or null when closed without saving.
Future<DatePlan?> showPlanEditor(
  BuildContext context, {
  required DateIdea idea,
  DatePlan? plan,
}) {
  // The sheet's route sits above wherever the scope was placed.
  final container = ProviderScope.containerOf(context);
  return showPaperSheet<DatePlan>(
    context,
    builder: (_) => UncontrolledProviderScope(
      container: container,
      child: PlanEditor(idea: idea, plan: plan),
    ),
  );
}

/// "Our plan" in three optional parts (when, where, a photo) and one save.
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
    final at = context.at;
    final when = _draft.when;
    final hasPhoto = _newPhoto != null || _draft.photoPath != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          atEyebrow(localized(context, widget.idea.title)),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AtType.eyebrow.copyWith(color: at.ink2),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            l10n.planEditTitle,
            style: AtType.lead.copyWith(
              fontSize: 28,
              height: 33 / 28,
              color: at.ink,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.planEditLead, style: AtType.small.copyWith(color: at.ink2)),
        const SizedBox(height: 18),
        PaperLabel(l10n.planWhenLabel),
        // The chips are 48 pt to touch and 30 to see: the air around them is
        // part of the gap.
        const SizedBox(height: 2),
        Wrap(
          spacing: 8,
          children: [
            AtChip(
              when == PlanWhen.date && _draft.date != null
                  ? planDayLabel(context, _draft.date!)
                  : l10n.planWhenDate,
              icon: AtIcons.calendar,
              hue: AtHue.cini,
              onPaper: true,
              on: when == PlanWhen.date,
              onPressed: () => _choose(PlanWhen.date),
            ),
            for (final w in const [
              PlanWhen.thisWeek,
              PlanWhen.thisWeekend,
              PlanWhen.nextWeek,
            ])
              AtChip(
                planWhenName(l10n, w),
                hue: AtHue.cini,
                onPaper: true,
                on: when == w,
                onPressed: () => _choose(when == w ? null : w),
              ),
          ],
        ),
        if (when == PlanWhen.date)
          PaperSwitchRow(
            title: l10n.planRemindLabel,
            value: _draft.remind,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(remind: v)),
          )
        else if (when != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              l10n.planBroadNote,
              style: AtType.cap.copyWith(color: at.ink2),
            ),
          ),
        const SizedBox(height: 18),
        PaperLabel(l10n.planVenueLabel),
        const SizedBox(height: 8),
        AtField(
          controller: _venue,
          hint: l10n.planVenueHint,
          icon: AtIcons.map,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 18),
        PaperLabel(l10n.planPhotoLabel),
        const SizedBox(height: 8),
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
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtLink(
                    l10n.planPhotoReplace,
                    onPaper: true,
                    onPressed: _saving ? null : _pickPhoto,
                  ),
                  AtLink(
                    l10n.planPhotoRemove,
                    onPaper: true,
                    onPressed: _saving ? null : _removePhoto,
                  ),
                ],
              ),
            ],
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AtButton(
              label: l10n.planPhotoAdd,
              icon: AtIcons.image,
              small: true,
              expand: false,
              onPressed: _saving ? null : _pickPhoto,
            ),
          ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          PaperProblem(_error!),
        ],
        const SizedBox(height: 22),
        AtButton(
          label: l10n.planSave,
          icon: AtIcons.check,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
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
