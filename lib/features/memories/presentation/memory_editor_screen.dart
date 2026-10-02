import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../dates/presentation/important_dates/date_widgets.dart'
    show CalendarTile;
import '../../session/presentation/session_controller.dart';
import '../data/photo_picker.dart';
import '../data/photo_processor.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'memory_visuals.dart';
import 'widgets/memory_photos.dart';

export 'memory_visuals.dart' show memoryCategoryName;

/// Creates or edits a memory, photo first: the pictures, a name, the day,
/// what kind of moment it was, an optional place and story. Photos are
/// re-encoded and stripped of location and device data on this device
/// before they leave it. Text saves first; photos then upload one by one,
/// each showing its own state, and any that fail stay here with a retry
/// while the memory itself is already saved.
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
  bool _permissionDenied = false;
  String? _notice;

  /// Set once the editor decided to close on its own (a finished save,
  /// "Bitti"): the discard guard must not stop that pop, even when the
  /// last built frame still showed unsaved changes (a save that completes
  /// within one frame never builds its `saving` frame).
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
      _permissionDenied = false;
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
      if (processed.isNotEmpty) unawaited(AtchaHaptics.selection());
      if (problem != null && mounted) {
        setState(
          () => _notice = problem == PhotoProblem.tooLarge
              ? l10n.memoryPhotoTooLarge
              : l10n.memoryPhotoUnreadable,
        );
      }
    } on PhotoPermissionDenied {
      if (mounted) setState(() => _permissionDenied = true);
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
      unawaited(AtchaHaptics.success());
      Toast.show(context, context.l10n.memorySaved, kind: ToastKind.success);
      _leave();
    } else if (s != null && s.saved && s.failedCount > 0) {
      setState(
        () => _notice = context.l10n.memoryPhotosPartialFail(s.failedCount),
      );
    }
  }

  /// Closes the editor without asking: everything worth keeping is saved.
  void _leave() {
    _leaving = true;
    // Navigator.pop, not maybePop: the guard of the last built frame may
    // predate the save, and pop does not consult it.
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  Future<void> _close(MemoryEditorState? s) async {
    if (_leaving) return;
    if (s != null && s.dirty && !s.saving) {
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
    _leave();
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
    final failedOnly = s.saved && s.failedCount > 0;
    final notice = _notice ?? s.failure?.message(l10n);

    return PopScope(
      canPop: _leaving || !s.dirty || s.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close(s));
      },
      child: AtchaPage(
        exit: AtchaPageExit.close,
        onExit: () => _close(s),
        notice: notice,
        bottom: failedOnly
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AtchaButton.primary(
                    label: l10n.memoryPhotoRetry,
                    icon: AtchaIcons.retry,
                    loading: s.saving,
                    onPressed: _controller.retryFailed,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  AtchaButton.tertiary(
                    label: l10n.memoryDone,
                    expand: true,
                    onPressed: s.saving ? null : _leave,
                  ),
                ],
              )
            : AtchaButton.primary(
                label: l10n.memorySave,
                loading: s.saving,
                haptic: AtchaHaptic.light,
                onPressed: draft.isValid && (s.dirty || s.memoryId == null)
                    ? _save
                    : null,
              ),
        children: [
          AtchaPageTitle(title: title),
          const SizedBox(height: AtchaSpace.xl),
          _TitleField(
            controller: _title,
            enabled: !s.saving,
            onChanged: (v) => _edit((d) => d.copyWith(title: v)),
          ),
          const SizedBox(height: AtchaSpace.xl),
          _PhotosSection(
            state: s,
            picking: _picking,
            onAdd: () => _addPhotos(s),
            onRemove: _controller.removePhoto,
            onRetry: _controller.retryFailed,
          ),
          if (_permissionDenied) ...[
            const SizedBox(height: AtchaSpace.md),
            _PermissionCard(onRetry: () => _addPhotos(s)),
          ],
          const SizedBox(height: AtchaSpace.md),
          const _PrivacyNote(),
          const SizedBox(height: AtchaSpace.x2l),
          _DateTile(
            day: draft.happenedOn,
            onPressed: s.saving ? null : () => _pickDate(draft),
          ),
          const SizedBox(height: AtchaSpace.xl),
          _Label(l10n.memoryFieldCategory),
          const SizedBox(height: AtchaSpace.sm),
          AbsorbPointer(
            absorbing: s.saving,
            child: Wrap(
              spacing: AtchaSpace.sm,
              runSpacing: AtchaSpace.sm,
              children: [
                for (final c in MemoryCategory.values)
                  AtchaChip(
                    label: memoryCategoryName(l10n, c),
                    icon: memoryCategoryIcon(c),
                    selected: draft.category == c,
                    // Not disabled while saving (a disabled selected chip
                    // loses its label); taps are absorbed instead.
                    onPressed: () => _edit((d) => d.copyWith(category: c)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.x2l),
          AtchaTextField(
            controller: _location,
            label: l10n.memoryFieldLocation,
            hint: l10n.memoryLocationHint,
            leading: AtchaIcons.location,
            maxLength: MemoryRules.locationMax,
            enabled: !s.saving,
            textCapitalization: TextCapitalization.words,
            onChanged: (v) => _edit((d) => d.copyWith(locationLabel: v)),
          ),
          const SizedBox(height: AtchaSpace.sm),
          _Note(icon: AtchaIcons.privacy, text: l10n.memoryLocationNote),
          const SizedBox(height: AtchaSpace.xl),
          AtchaTextArea(
            controller: _body,
            label: l10n.memoryFieldBody,
            hint: l10n.memoryBodyHint,
            maxLength: MemoryRules.bodyMax,
            enabled: !s.saving,
            onChanged: (v) => _edit((d) => d.copyWith(body: v)),
          ),
          const SizedBox(height: AtchaSpace.lg),
        ],
      ),
    );
  }
}

/// The name, set large like the title it will become.
class _TitleField extends StatelessWidget {
  const _TitleField({
    required this.controller,
    required this.onChanged,
    required this.enabled,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(l10n.memoryFieldTitle),
        const SizedBox(height: AtchaSpace.xs),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLength: MemoryRules.titleMax,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          cursorColor: colors.rose,
          style: type.title2.copyWith(color: colors.textPrimary),
          decoration:
              atchaBareInputDecoration(
                context,
                hint: l10n.memoryTitlePlaceholder,
              ).copyWith(
                hintStyle: type.title2.copyWith(color: colors.textTertiary),
              ),
          onChanged: onChanged,
        ),
        const SizedBox(height: AtchaSpace.sm),
        Container(height: 1, color: colors.borderSubtle),
      ],
    );
  }
}

class _PhotosSection extends StatelessWidget {
  const _PhotosSection({
    required this.state,
    required this.picking,
    required this.onAdd,
    required this.onRemove,
    required this.onRetry,
  });

  final MemoryEditorState state;
  final bool picking;
  final VoidCallback onAdd;
  final void Function(EditorPhoto) onRemove;
  final VoidCallback onRetry;

  static const _height = 168.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    final colors = context.colors;
    final canAdd = s.canAddPhotos && !s.saving && !picking;
    final count = Text(
      l10n.memoryPhotosCount(s.photos.length, MemoryRules.photosPerMemory),
      style: context.type
          .tabular(context.type.caption)
          .copyWith(color: colors.textTertiary),
    );
    if (s.photos.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _Label(l10n.memoryPhotosTitle)),
              count,
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          AddPhotoTile(large: true, onPressed: canAdd ? onAdd : null),
        ],
      );
    }
    final local = [
      for (final p in s.photos)
        if (p.isLocal) p,
    ];
    final uploading = s.saving && s.saved && local.isNotEmpty;
    final total = s.photos.length;
    final done = total - local.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _Label(l10n.memoryPhotosTitle)),
            count,
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        SizedBox(
          height: _height,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final (i, p) in s.photos.indexed) ...[
                if (i > 0) const SizedBox(width: AtchaSpace.sm),
                SizedBox(
                  width: _height * 0.78,
                  child: EditorPhotoTile(
                    key: ValueKey(p.isLocal ? p.key : p.remote!.id),
                    photo: p,
                    index: i,
                    saving: s.saving,
                    onRemove: s.saving ? null : () => onRemove(p),
                    onRetry: s.saving ? null : onRetry,
                  ).atchaPop(),
                ),
              ],
              if (s.canAddPhotos) ...[
                const SizedBox(width: AtchaSpace.sm),
                SizedBox(
                  width: _height * 0.6,
                  child: AddPhotoTile(onPressed: canAdd ? onAdd : null),
                ),
              ],
            ],
          ),
        ),
        if (uploading) ...[
          const SizedBox(height: AtchaSpace.md),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.memoryUploadProgress(done, total),
              style: context.type.caption.copyWith(color: colors.textSecondary),
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          AtchaProgressBar(value: total == 0 ? 0 : done / total),
        ],
      ],
    );
  }
}

/// No photo permission: what happened and how to fix it, where the photos
/// would be.
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: GlassSurface(
        strong: true,
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AtchaIcons.lock,
                  size: AtchaIcons.scaled(context, AtchaIcons.size),
                  color: colors.terracotta,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Text(
                    l10n.memoryPermissionTitle,
                    style: context.type.headline.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.memoryPhotoPermission,
              style: context.type.subhead.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AtchaSpace.sm),
            AtchaButton.secondary(
              label: l10n.commonRetry,
              icon: AtchaIcons.retry,
              compact: true,
              expand: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    ).atchaEntrance();
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.xxs),
          child: Icon(
            AtchaIcons.lockFill,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: colors.rose,
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.memoryPrivacyTitle}. ',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: context.type.bodyStrong.fontWeight,
                  ),
                ),
                TextSpan(text: l10n.memoryPhotoPrivacy),
              ],
            ),
            style: context.type.footnote.copyWith(color: colors.textTertiary),
          ),
        ),
      ],
    );
  }
}

/// The day, as a calendar leaf and in words.
class _DateTile extends StatelessWidget {
  const _DateTile({required this.day, required this.onPressed});

  final DateTime day;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final words = memoryLongDay(context, day);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.memoryFieldDate,
      semanticValue: words,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.all(AtchaSpace.md),
        decoration: BoxDecoration(
          color: state.highlighted
              ? Color.alphaBlend(colors.pressOverlay, colors.glass)
              : colors.glass,
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Row(
          children: [
            CalendarTile(date: day),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.memoryFieldDate,
                    style: context.type.caption.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    words,
                    style: context.type.bodyStrong.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              AtchaIcons.edit,
              size: AtchaIcons.sizeSmall,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.type.caption.copyWith(color: context.colors.textTertiary),
  );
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
