import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/session_controller.dart';
import '../data/photo_picker.dart';
import '../data/photo_processor.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'widgets/memory_photos.dart';

/// Category labels for the editor (every category, `moment` included).
String memoryCategoryName(AppLocalizations l10n, MemoryCategory c) =>
    switch (c) {
      MemoryCategory.moment => l10n.memoryCategoryMoment,
      MemoryCategory.trip => l10n.timelineMemoryTrip,
      MemoryCategory.date => l10n.timelineMemoryDate,
      MemoryCategory.home => l10n.timelineMemoryHome,
      MemoryCategory.milestone => l10n.timelineMemoryMilestone,
      MemoryCategory.other => l10n.memoryCategoryOther,
    };

/// Creates or edits a memory: title, day, kind, an optional place label and
/// story, and up to ten photos. Text saves first; photos then upload one by
/// one, and any that fail stay here with a retry while the memory itself is
/// already saved.
class MemoryEditorScreen extends ConsumerStatefulWidget {
  const MemoryEditorScreen({super.key, this.memoryId});

  /// Null creates a new memory.
  final String? memoryId;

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
    final async = ref.watch(memoryEditorProvider(widget.memoryId));
    // The memory is saved into the signed-in couple's space.
    ref.watch(sessionProvider);
    final s = async.value;
    final title = widget.memoryId == null
        ? l10n.memoryNewTitle
        : l10n.memoryEditTitle;

    if (s == null) {
      return AtchaPage(
        exit: AtchaPageExit.close,
        children: [
          AtchaPageTitle(title: title),
          const SizedBox(height: AtchaSpace.x2l),
          if (async.hasError && !async.isLoading)
            mapError(async.error!) == const BackendFailure(BackendCode.notFound)
                ? EmptyState(
                    title: l10n.memoryNotFoundTitle,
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
      child: AtchaPage(
        exit: AtchaPageExit.close,
        onExit: _close,
        notice: notice,
        bottom: failedOnly
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AtchaButton.primary(
                    label: l10n.memoryPhotoRetry,
                    loading: s.saving,
                    onPressed: _controller.retryFailed,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  AtchaButton.tertiary(
                    label: l10n.memoryDone,
                    expand: true,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              )
            : AtchaButton.primary(
                label: l10n.memorySave,
                loading: s.saving,
                onPressed: draft.isValid && (s.dirty || s.memoryId == null)
                    ? _save
                    : null,
              ),
        children: [
          AtchaPageTitle(title: title),
          const SizedBox(height: AtchaSpace.x2l),
          AtchaTextField(
            controller: _title,
            label: l10n.memoryFieldTitle,
            hint: l10n.memoryTitleHint,
            maxLength: MemoryRules.titleMax,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (v) => _edit((d) => d.copyWith(title: v)),
          ),
          const SizedBox(height: AtchaSpace.lg),
          AtchaDateField(
            label: l10n.memoryFieldDate,
            value: DateFormat.yMMMMd(locale).format(draft.happenedOn),
            onPressed: s.saving ? null : () => _pickDate(draft),
          ),
          const SizedBox(height: AtchaSpace.xl),
          Text(
            l10n.memoryFieldCategory,
            style: context.type.caption.copyWith(
              color: context.colors.textTertiary,
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              for (final c in MemoryCategory.values)
                AtchaChip(
                  label: memoryCategoryName(l10n, c),
                  selected: draft.category == c,
                  onPressed: () => _edit((d) => d.copyWith(category: c)),
                ),
            ],
          ),
          const SizedBox(height: AtchaSpace.x2l),
          Row(
            children: [
              Expanded(child: SectionHeader(title: l10n.memoryPhotosTitle)),
              Text(
                l10n.memoryPhotosCount(
                  s.photos.length,
                  MemoryRules.photosPerMemory,
                ),
                style: context.type.caption.copyWith(
                  color: context.colors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.md),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AtchaSpace.sm,
            crossAxisSpacing: AtchaSpace.sm,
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
          const SizedBox(height: AtchaSpace.md),
          _Note(icon: AtchaIcons.lock, text: l10n.memoryPhotoPrivacy),
          const SizedBox(height: AtchaSpace.x2l),
          AtchaTextField(
            controller: _location,
            label: l10n.memoryFieldLocation,
            hint: l10n.memoryLocationHint,
            maxLength: MemoryRules.locationMax,
            textCapitalization: TextCapitalization.words,
            onChanged: (v) => _edit((d) => d.copyWith(locationLabel: v)),
          ),
          const SizedBox(height: AtchaSpace.sm),
          _Note(icon: AtchaIcons.location, text: l10n.memoryLocationNote),
          const SizedBox(height: AtchaSpace.xl),
          AtchaTextArea(
            controller: _body,
            label: l10n.memoryFieldBody,
            hint: l10n.memoryBodyHint,
            maxLength: MemoryRules.bodyMax,
            onChanged: (v) => _edit((d) => d.copyWith(body: v)),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: colors.textTertiary,
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: Text(
            text,
            style: context.type.caption.copyWith(color: colors.textTertiary),
          ),
        ),
      ],
    );
  }
}
