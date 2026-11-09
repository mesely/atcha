import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../session/presentation/session_controller.dart';
import '../data/photo_picker.dart';
import '../data/photo_processor.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'plan_memory_import.dart';
import 'widgets/busy_button.dart';
import 'widgets/memory_category.dart';
import 'widgets/memory_photos.dart';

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
      title: 'Planlardan aktar',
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
    final ok = await _controller.save();
    if (!mounted) return;
    final s = ref.read(memoryEditorProvider(widget.memoryId)).value;
    if (ok) {
      Toast.show(context, context.l10n.memorySaved, kind: ToastKind.success);
      _leave();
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
    final at = context.at;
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
    final labelStyle = AtType.cap.copyWith(color: at.ivory2);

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
                label: l10n.memorySave,
                kind: AtButtonKind.canvas,
                busy: s.saving,
                onPressed: draft.isValid && (s.dirty || s.memoryId == null)
                    ? _save
                    : null,
              ),
        children: [
          if (widget.memoryId == null) ...[
            AtButton(
              key: const ValueKey('import-plan'),
              label: 'Planlardan aktar',
              kind: AtButtonKind.ghost,
              small: true,
              expand: false,
              icon: AtIcons.calendar,
              onPressed: s.saving || _picking ? null : _importPlan,
            ),
            const SizedBox(height: 20),
          ],
          _Labelled(
            label: l10n.memoryFieldTitle,
            child: AtField(
              controller: _title,
              onPaper: false,
              hint: l10n.memoryTitleHint,
              semanticLabel: l10n.memoryFieldTitle,
              maxLength: MemoryRules.titleMax,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (v) => _edit((d) => d.copyWith(title: v)),
            ),
          ),
          const SizedBox(height: 18),
          _Labelled(
            label: l10n.memoryFieldDate,
            child: _DateRow(
              label: l10n.memoryFieldDate,
              value: DateFormat.yMMMMd(locale).format(draft.happenedOn),
              onPressed: s.saving ? null : () => _pickDate(draft),
            ),
          ),
          const SizedBox(height: 22),
          Text(l10n.memoryFieldCategory, style: labelStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in MemoryCategory.values)
                AtChip(
                  memoryCategoryName(l10n, c),
                  hue: AtHue.kraft,
                  on: draft.category == c,
                  onPressed: () => _edit((d) => d.copyWith(category: c)),
                ),
            ],
          ),
          AtSectionHeader(
            l10n.memoryPhotosTitle,
            meta: l10n.memoryPhotosCount(
              s.photos.length,
              MemoryRules.photosPerMemory,
            ),
            top: 30,
            bottom: 12,
          ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final (i, p) in s.photos.indexed)
                EditorPhotoTile(
                  key: ValueKey(p.isLocal ? p.key : p.remote!.id),
                  photo: p,
                  index: i,
                  onRemove: s.saving ? null : () => _controller.removePhoto(p),
                  onRetry: s.saving ? null : _controller.retryFailed,
                ),
              if (s.canAddPhotos)
                AddPhotoTile(
                  onPressed: s.saving || _picking ? null : () => _addPhotos(s),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _Note(icon: AtIcons.key, text: l10n.memoryPhotoPrivacy),
          const SizedBox(height: 28),
          _Labelled(
            label: l10n.memoryFieldLocation,
            child: AtField(
              controller: _location,
              onPaper: false,
              icon: AtIcons.map,
              hint: l10n.memoryLocationHint,
              semanticLabel: l10n.memoryFieldLocation,
              maxLength: MemoryRules.locationMax,
              textCapitalization: TextCapitalization.words,
              onChanged: (v) => _edit((d) => d.copyWith(locationLabel: v)),
            ),
          ),
          const SizedBox(height: 8),
          _Note(icon: AtIcons.info, text: l10n.memoryLocationNote),
          const SizedBox(height: 22),
          _Labelled(
            label: l10n.memoryFieldBody,
            child: AtField(
              controller: _body,
              onPaper: false,
              hint: l10n.memoryBodyHint,
              semanticLabel: l10n.memoryFieldBody,
              maxLength: MemoryRules.bodyMax,
              minLines: 5,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) => _edit((d) => d.copyWith(body: v)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small label over a field, on the canvas.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          label,
          style: AtType.cap.copyWith(color: context.at.ivory2),
        ),
      ),
      child,
    ],
  );
}

/// The day, as a field that opens the date picker.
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
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: at.ivory.withValues(alpha: state.highlighted ? .12 : .08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            AtIcon(AtIcons.calendar, size: 20, color: at.ivory2),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value,
                style: AtType.body.copyWith(
                  color: at.ivory,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            AtIcon(AtIcons.chevD, size: 18, color: at.ivory3),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtIcon(icon, size: 18, color: at.ivory3),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: AtType.cap.copyWith(color: at.ivory3)),
        ),
      ],
    );
  }
}
