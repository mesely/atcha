import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../question/presentation/widgets/session_faces.dart';
import '../../session/presentation/session_controller.dart';
import '../data/photo_picker.dart';
import '../data/photo_processor.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'plan_memory_import.dart';
import 'widgets/busy_button.dart';
import 'widgets/memory_category.dart';
import 'widgets/memory_photos.dart';
import 'widgets/memory_week.dart';

export 'widgets/memory_category.dart' show memoryCategoryName;

/// Creates or edits a memory: title, day, kind, an optional place label and
/// story, and up to ten photos. Text saves first; photos then upload one by
/// one, and any that fail stay here with a retry while the memory itself is
/// already saved.
class MemoryEditorScreen extends ConsumerStatefulWidget {
  const MemoryEditorScreen({
    super.key,
    this.memoryId,
    this.initialPlanId,
    this.initialTitle,
  });

  /// Null creates a new memory.
  final String? memoryId;

  /// A past plan to fill the new memory from ("Nasıldı?" in Geçmiş).
  final String? initialPlanId;

  /// A title to start from (Bugün's "Bu akşam birlikte", 1.2).
  final String? initialTitle;

  @override
  ConsumerState<MemoryEditorScreen> createState() => _MemoryEditorScreenState();
}

class _MemoryEditorScreenState extends ConsumerState<MemoryEditorScreen> {
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _body = TextEditingController();
  bool _seeded = false;
  bool _picking = false;
  String? _notice;

  /// Set once a save succeeded: the editor leaves without the discard
  /// guard, even when the save landed before a `saving` frame was built
  /// (the PopScope of the last build may still read "dirty").
  bool _leaving = false;

  MemoryEditorController get _controller =>
      ref.read(memoryEditorProvider(widget.memoryId).notifier);

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _body.dispose();
    super.dispose();
  }

  void _seed(MemoryEditorState s) {
    if (_seeded) return;
    _seeded = true;
    _title.text = s.draft.title;
    _location.text = s.draft.locationLabel;
    _body.text = s.draft.body;
  }

  void _edit(MemoryDraft Function(MemoryDraft d) change) {
    final s = ref.read(memoryEditorProvider(widget.memoryId)).value;
    if (s != null) _controller.edit(change(s.draft));
  }

  Future<void> _importPlan() async {
    final planId = await showAtchaBottomSheet<String>(
      context,
      title: context.l10n.memoryImportPlan,
      builder: (c) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: Consumer(
          builder: (c, ref, _) {
            final async = ref.watch(dateIdeasProvider);
            final data = async.value;
            if (data == null) {
              return async.hasError
                  ? ErrorState(
                      message: mapError(async.error!).message(c.l10n),
                      onRetry: () => ref.invalidate(dateIdeasProvider),
                    )
                  : const Center(child: AtchaSpinner());
            }
            final plans = data.plans.values.toList()
              ..sort(
                (a, b) => (b.updatedAt ?? DateTime(1970)).compareTo(
                  a.updatedAt ?? DateTime(1970),
                ),
              );
            return ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 440),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (plans.isEmpty)
                      Text(
                        c.l10n.memoryEditorNoPlans,
                        style: c.type.body.copyWith(color: c.inkSecondary),
                      ),
                    for (final p in plans)
                      if (data.idea(p.ideaId) case final idea?)
                        AtchaListTile(
                          title: idea.title.resolve(
                            Localizations.localeOf(c).languageCode,
                          ),
                          subtitle: p.venue,
                          onPressed: () => Navigator.of(c).pop(p.planId),
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
    if (planId == null || !mounted) return;
    await _applyPlan(planId);
  }

  @override
  void initState() {
    super.initState();
    final title = widget.initialTitle?.trim();
    if (widget.memoryId == null && title != null && title.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final current = await ref.read(
          memoryEditorProvider(widget.memoryId).future,
        );
        if (!mounted || current.draft.title.isNotEmpty) return;
        _controller.edit(current.draft.copyWith(title: title));
        _title.text = title;
      });
    }
    final planId = widget.initialPlanId;
    if (planId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // The editor's state loads first; then the plan fills it in.
        await ref.read(memoryEditorProvider(widget.memoryId).future);
        await ref.read(dateIdeasProvider.future);
        if (mounted) await _applyPlan(planId);
      });
    }
  }

  Future<void> _applyPlan(String planId) async {
    final data = ref.read(dateIdeasProvider).value;
    final plan = data?.planById(planId);
    final idea = plan == null ? null : data?.idea(plan.ideaId);
    if (plan == null || idea == null) return;
    final current = ref.read(memoryEditorProvider(widget.memoryId)).value;
    if (current == null || current.saving) return;
    final draft = memoryFromPlan(
      idea,
      plan,
      Localizations.localeOf(context).languageCode,
      ref.read(clockProvider)(),
    );
    _controller.edit(
      current.draft.copyWith(
        title: draft.title,
        happenedOn: draft.happenedOn,
        locationLabel: draft.locationLabel,
        category: draft.category,
      ),
    );
    _title.text = draft.title;
    _location.text = draft.locationLabel;
    if (plan.photoPath == null || !current.canAddPhotos) return;
    setState(() => _picking = true);
    try {
      final bytes = await ref.read(planPhotoImportProvider)(plan.photoPath!);
      final photo = await ref.read(photoProcessorProvider).process(bytes);
      if (mounted) _controller.addPhotos([photo]);
    } on Object {
      if (mounted) {
        setState(() => _notice = context.l10n.memoryEditorPlanPhotoFailed);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _pickDate(MemoryDraft draft) async {
    final today = ref.read(clockProvider)();
    final picked = await showAtchaDatePicker(
      context,
      title: context.l10n.memoryDateSheetTitle,
      initial: draft.happenedOn,
      first: MemoryRules.earliest,
      last: today,
    );
    if (picked != null) _edit((d) => d.copyWith(happenedOn: picked));
  }

  Future<void> _addPhotos(MemoryEditorState s) async {
    if (_picking) return;
    final l10n = context.l10n;
    setState(() {
      _picking = true;
      _notice = null;
    });
    try {
      final raw = await ref
          .read(photoPickerProvider)
          .pick(limit: MemoryRules.photosPerMemory - s.photos.length);
      final processor = ref.read(photoProcessorProvider);
      final processed = <ProcessedPhoto>[];
      PhotoProblem? problem;
      for (final bytes in raw) {
        try {
          processed.add(await processor.process(bytes));
        } on PhotoProcessingException catch (e) {
          problem = e.problem;
        }
      }
      _controller.addPhotos(processed);
      if (problem != null && mounted) {
        setState(
          () => _notice = problem == PhotoProblem.tooLarge
              ? l10n.memoryPhotoTooLarge
              : l10n.memoryPhotoUnreadable,
        );
      }
    } on PhotoPermissionDenied {
      if (mounted) setState(() => _notice = l10n.memoryPhotoPermission);
    } on Object {
      if (mounted) setState(() => _notice = l10n.memoryPhotoUnreadable);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    setState(() => _notice = null);
    // A new memory may be this week's first: the streak as it stood before.
    final before = widget.memoryId == null ? await memoryStreakNow(ref) : null;
    final ok = await _controller.save();
    if (!mounted) return;
    final s = ref.read(memoryEditorProvider(widget.memoryId)).value;
    if (ok) {
      Toast.show(context, context.l10n.memorySaved, kind: ToastKind.success);
      await celebrateMemoryWeek(context, ref, before);
      if (mounted) _leave();
    } else if (s != null && s.saved && s.failedCount > 0) {
      setState(
        () => _notice = context.l10n.memoryPhotosPartialFail(s.failedCount),
      );
    }
  }

  /// Pops past the discard guard (after a successful save, or when nothing
  /// is left to lose). `Navigator.pop` does not consult PopScope.
  void _leave() {
    _leaving = true;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  /// Asks before dropping unsaved changes. Reads the live editor state, not
  /// the one captured by the last build.
  Future<void> _close() async {
    final s = ref.read(memoryEditorProvider(widget.memoryId)).value;
    if (!_leaving && s != null && s.dirty && !s.saving) {
      final l10n = context.l10n;
      final discard = await showAtchaConfirm(
        context,
        title: l10n.memoryDiscardTitle,
        message: l10n.memoryDiscardBody,
        confirmLabel: l10n.memoryDiscardConfirm,
        destructive: true,
      );
      if (!discard || !mounted) return;
    }
    if (mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(memoryEditorProvider(widget.memoryId));
    // The memory is saved into the signed-in couple's space.
    ref.watch(sessionProvider);
    final s = async.value;
    final title = widget.memoryId == null
        ? l10n.memoryNewTitle
        : l10n.memoryEditTitle;

    if (s == null) {
      return AtPage(
        title: title,
        exit: AtchaPageExit.close,
        children: [
          const SizedBox(height: 8),
          if (async.hasError && !async.isLoading)
            mapError(async.error!) == const BackendFailure(BackendCode.notFound)
                ? EmptyState(
                    title: l10n.memoryNotFoundTitle,
                    motif: AtchaStateKind.missing,
                    message: l10n.memoryNotFoundBody,
                  )
                : ErrorState(
                    title: l10n.memoryLoadErrorTitle,
                    message: mapError(async.error!).message(l10n),
                    onRetry: () =>
                        ref.invalidate(memoryEditorProvider(widget.memoryId)),
                  )
          else
            Skeleton(child: SkeletonBox.lines(6, height: 20)),
        ],
      );
    }
    _seed(s);

    final draft = s.draft;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final failedOnly = s.saved && s.failedCount > 0;
    final notice = _notice ?? s.failure?.message(l10n);

    return PopScope(
      canPop: _leaving || !s.dirty || s.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: AtPage(
        title: title,
        exit: AtchaPageExit.close,
        onExit: _close,
        notice: notice,
        bottom: failedOnly
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BusyAtButton(
                    label: l10n.memoryPhotoRetry,
                    kind: AtButtonKind.canvas,
                    busy: s.saving,
                    onPressed: _controller.retryFailed,
                  ),
                  const SizedBox(height: 4),
                  AtLink(
                    l10n.memoryDone,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              )
            : BusyAtButton(
                key: const ValueKey('memory-save'),
                label: l10n.memorySave,
                kind: AtButtonKind.canvas,
                busy: s.saving,
                // Never a faded button: without a title it says what is
                // missing; with nothing changed it simply closes.
                onPressed: !draft.isValid
                    ? () => setState(() => _notice = l10n.memoryTitleNeeded)
                    : s.dirty || s.memoryId == null
                    ? _save
                    : _leave,
              ),
        actions: [
          if (widget.memoryId == null)
            AtIconButton(
              AtIcons.calendar,
              key: const ValueKey('import-plan'),
              semanticLabel: l10n.memoryImportPlan,
              onPressed: s.saving || _picking ? null : _importPlan,
            ),
        ],
        children: [
          const SizedBox(height: 10),
          _MemoryPaper(
            photos: _EditorPhotos(
              state: s,
              picking: _picking,
              onAdd: () => _addPhotos(s),
              onRemove: _controller.removePhoto,
              onRetry: _controller.retryFailed,
            ),
            title: AtField(
              controller: _title,
              hint: l10n.memoryTitleHint,
              semanticLabel: l10n.memoryFieldTitle,
              maxLength: MemoryRules.titleMax,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (v) {
                if (_notice != null) setState(() => _notice = null);
                _edit((d) => d.copyWith(title: v));
              },
            ),
            date: _DateRow(
              label: l10n.memoryFieldDate,
              value: DateFormat.yMMMMd(locale).format(draft.happenedOn),
              onPressed: s.saving ? null : () => _pickDate(draft),
            ),
            kind: _KindChoice(
              selected: draft.category,
              onSelect: (c) => _edit((d) => d.copyWith(category: c)),
            ),
            story: AtField(
              controller: _body,
              hint: l10n.memoryBodyHint,
              semanticLabel: l10n.memoryFieldBody,
              maxLength: MemoryRules.bodyMax,
              minLines: 4,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) => _edit((d) => d.copyWith(body: v)),
            ),
            place: AtField(
              controller: _location,
              icon: AtIcons.map,
              hint: l10n.memoryLocationHint,
              semanticLabel: l10n.memoryFieldLocation,
              maxLength: MemoryRules.locationMax,
              textCapitalization: TextCapitalization.words,
              onChanged: (v) => _edit((d) => d.copyWith(locationLabel: v)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The memory itself, as one taped paper: its photos on top, then its name,
/// its day, its kind, its story and its place, and the two of you at the foot
/// with who sees it.
class _MemoryPaper extends StatelessWidget {
  const _MemoryPaper({
    required this.photos,
    required this.title,
    required this.date,
    required this.kind,
    required this.story,
    required this.place,
  });

  final Widget photos;
  final Widget title;
  final Widget date;
  final Widget kind;
  final Widget story;
  final Widget place;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final label = AtType.cap.copyWith(color: at.ink2);
    Widget field(String name, Widget child, {double top = 16}) => Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: label),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
    return AtPaper(
      key: const ValueKey('memory-paper'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      tapes: const [AtTapeSpec.centre(AtHue.kraft)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          photos,
          field(l10n.memoryFieldTitle, title, top: 20),
          field(l10n.memoryFieldDate, date),
          field(l10n.memoryFieldCategory, kind),
          field(l10n.memoryFieldBody, story),
          field(l10n.memoryFieldLocation, place),
          const SizedBox(height: 18),
          Row(
            children: [
              const SessionAvPair(size: 26, onPaper: true),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.memoryPrivacyNote,
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The kind of memory: six even pills on the paper, three to a row.
class _KindChoice extends StatelessWidget {
  const _KindChoice({required this.selected, required this.onSelect});

  final MemoryCategory selected;
  final ValueChanged<MemoryCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    const kinds = MemoryCategory.values;
    Widget pill(MemoryCategory c) {
      final on = c == selected;
      return AtchaPressable(
        onPressed: () => onSelect(c),
        semanticLabel: memoryCategoryName(l10n, c),
        selected: on,
        inMutuallyExclusiveGroup: true,
        excludeChildSemantics: true,
        borderRadius: BorderRadius.circular(22),
        builder: (context, state) => Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: ShapeDecoration(
            color: on
                ? at.hue(AtHue.kraft).ink
                : at.ink.withValues(alpha: state.highlighted ? .1 : .05),
            shape: StadiumBorder(
              side: on
                  ? BorderSide.none
                  : BorderSide(color: at.ink.withValues(alpha: .18), width: 1.2),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              memoryCategoryName(l10n, c),
              maxLines: 1,
              style: AtType.cap.copyWith(
                color: on ? const Color(0xFF2B0B17) : at.ink,
                fontWeight: on ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    Widget row(Iterable<MemoryCategory> cs) => Row(
      children: [
        for (final (i, c) in cs.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: pill(c)),
        ],
      ],
    );
    return Column(
      children: [
        row(kinds.take(3)),
        const SizedBox(height: 8),
        row(kinds.skip(3)),
      ],
    );
  }
}

/// The photos on the paper: one big well to pick from while there are none,
/// then a grid of prints with a tile for more.
class _EditorPhotos extends StatelessWidget {
  const _EditorPhotos({
    required this.state,
    required this.picking,
    required this.onAdd,
    required this.onRemove,
    required this.onRetry,
  });

  final MemoryEditorState state;
  final bool picking;
  final VoidCallback onAdd;
  final ValueChanged<EditorPhoto> onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final s = state;
    final add = s.saving || picking ? null : onAdd;
    if (s.photos.isEmpty) return AddPhotoWell(onPressed: add);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AtEyebrow(l10n.memoryPhotosTitle, onPaper: true),
            ),
            Text(
              l10n.memoryPhotosCount(
                s.photos.length,
                MemoryRules.photosPerMemory,
              ),
              style: AtType.cap.copyWith(color: at.ink2),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (final (i, p) in s.photos.indexed)
              EditorPhotoTile(
                key: ValueKey(p.isLocal ? p.key : p.remote!.id),
                photo: p,
                index: i,
                onRemove: s.saving ? null : () => onRemove(p),
                onRetry: s.saving ? null : onRetry,
              ),
            if (s.canAddPhotos) AddPhotoTile(onPressed: add),
          ],
        ),
      ],
    );
  }
}

/// The day, as a field on the paper that opens the date picker.
class _DateRow extends StatelessWidget {
  const _DateRow({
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
      scaleOnPress: false,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: state.highlighted ? at.paper2 : at.paper2.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: at.ink.withValues(alpha: .1)),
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
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            AtIcon(AtIcons.chevD, size: 18, color: at.ink3),
          ],
        ),
      ),
    );
  }
}
