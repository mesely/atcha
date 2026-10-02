import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_providers.dart';
import '../data/memory_repository.dart';
import 'memory_editor_screen.dart';
import 'memory_providers.dart';
import 'widgets/memory_photos.dart';

/// One memory: its photos, the day, who added it, the place and the story.
/// Edit and delete sit in the bar; delete always asks first.
class MemoryDetailScreen extends ConsumerStatefulWidget {
  const MemoryDetailScreen({super.key, required this.memoryId});

  final String memoryId;

  @override
  ConsumerState<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends ConsumerState<MemoryDetailScreen> {
  bool _deleting = false;
  String? _notice;

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showAtchaConfirm(
      context,
      title: l10n.memoryDeleteTitle,
      message: l10n.memoryDeleteBody,
      confirmLabel: l10n.memoryDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _deleting = true;
      _notice = null;
    });
    try {
      await ref.read(memoryRepositoryProvider).delete(widget.memoryId);
      ref
        ..invalidate(usTimelineProvider)
        ..invalidate(memoriesProvider);
      if (!mounted) return;
      await Navigator.of(context).maybePop();
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _deleting = false;
          _notice = mapError(e).message(l10n);
        });
      }
    }
  }

  Future<void> _edit() async {
    await context.push(Routes.editMemory(widget.memoryId));
    if (mounted) ref.invalidate(memoryProvider(widget.memoryId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final async = ref.watch(memoryProvider(widget.memoryId));
    final memory = async.value;
    final session = ref.watch(sessionProvider).value;

    if (memory == null) {
      final failure = async.hasError ? mapError(async.error!) : null;
      return AtchaPage(
        children: [
          if (failure == const BackendFailure(BackendCode.notFound))
            EmptyState(
              title: l10n.memoryNotFoundTitle,
              message: l10n.memoryNotFoundBody,
            )
          else if (failure != null && !async.isLoading)
            ErrorState(
              title: l10n.memoryLoadErrorTitle,
              message: failure.message(l10n),
              onRetry: () => ref.invalidate(memoryProvider(widget.memoryId)),
            )
          else
            Skeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AspectRatio(
                    aspectRatio: 4 / 3,
                    child: SkeletonBox(
                      height: double.infinity,
                      radius: AtchaRadius.mdAll,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xl),
                  const SkeletonBox(width: 140, height: 12),
                  const SizedBox(height: AtchaSpace.md),
                  const SkeletonBox(height: 28),
                  const SizedBox(height: AtchaSpace.xl),
                  SkeletonBox.lines(3),
                ],
              ),
            ),
        ],
      );
    }

    final locale = Localizations.localeOf(context).toLanguageTag();
    final mine = memory.createdBy == session?.userId;
    final partner = session?.partner?.firstName ?? '';
    final author = mine
        ? l10n.timelineMemoryByMe
        : l10n.timelineMemoryByPartner(
            partner.isEmpty ? l10n.partnerFallbackName : partner,
          );
    final photos = memory.photos;

    return AtchaPage(
      notice: _notice,
      onRefresh: () async {
        ref.invalidate(memoryProvider(widget.memoryId));
        await ref
            .read(memoryProvider(widget.memoryId).future)
            .catchError((Object _) => memory);
      },
      actions: [
        AtchaIconButton(
          icon: AtchaIcons.edit,
          semanticLabel: l10n.memoryEditAction,
          onPressed: _deleting ? null : _edit,
        ),
        AtchaIconButton(
          icon: AtchaIcons.delete,
          semanticLabel: l10n.memoryDeleteAction,
          onPressed: _deleting ? null : _delete,
        ),
      ],
      children: [
        if (photos.isNotEmpty) ...[
          StoredPhoto(
            path: photos.first.storagePath,
            semanticLabel: l10n.memoryPhotoOf(1),
            aspectRatio: photos.first.aspectRatio.clamp(0.8, 1.6),
          ),
          if (photos.length > 1) ...[
            const SizedBox(height: AtchaSpace.sm),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AtchaSpace.sm,
              crossAxisSpacing: AtchaSpace.sm,
              children: [
                for (final (i, p) in photos.skip(1).indexed)
                  StoredPhoto(
                    path: p.storagePath,
                    semanticLabel: l10n.memoryPhotoOf(i + 2),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AtchaSpace.x2l),
        ],
        Eyebrow.parts([
          memoryCategoryName(l10n, memory.category),
          DateFormat.yMMMMd(locale).format(memory.happenedOn),
        ]),
        const SizedBox(height: AtchaSpace.md),
        Semantics(
          header: true,
          child: Text(
            memory.title,
            style: type.title2.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Wrap(
          spacing: AtchaSpace.lg,
          runSpacing: AtchaSpace.xs,
          children: [
            Text(
              author,
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
            if (memory.locationLabel case final place?)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AtchaIcons.location,
                    size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                    color: colors.textTertiary,
                  ),
                  const SizedBox(width: AtchaSpace.xs),
                  Flexible(
                    child: Text(
                      place,
                      style: type.caption.copyWith(color: colors.textTertiary),
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (memory.body case final body?) ...[
          const SizedBox(height: AtchaSpace.xl),
          Text(body, style: type.body.copyWith(color: colors.textPrimary)),
        ],
      ],
    );
  }
}
