import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../data/stored_photo_image.dart';
import '../memory_providers.dart';

/// A stored photo, shown through a short-lived signed URL. While the URL is
/// being signed, or when it fails, the tile shows the quiet placeholder.
class StoredPhoto extends ConsumerWidget {
  const StoredPhoto({
    super.key,
    required this.path,
    required this.semanticLabel,
    this.aspectRatio = 1,
    this.onPressed,
  });

  final String path;
  final String semanticLabel;
  final double aspectRatio;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MediaTile(
      semanticLabel: semanticLabel,
      aspectRatio: aspectRatio,
      image: ResizeImage(
        ref.watch(storedPhotoProvider(path)),
        width: photoDecodeWidth(400, MediaQuery.devicePixelRatioOf(context)),
        policy: ResizeImagePolicy.fit,
      ),
      onPressed: onPressed,
    );
  }
}

/// One photo in the editor grid: stored or local, with its upload state
/// and a remove control.
class EditorPhotoTile extends StatelessWidget {
  const EditorPhotoTile({
    super.key,
    required this.photo,
    required this.index,
    required this.onRemove,
    required this.onRetry,
  });

  final EditorPhoto photo;
  final int index;
  final VoidCallback? onRemove;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final label = l10n.memoryPhotoOf(index + 1);
    final Widget image = photo.isLocal
        ? MediaTile(
            semanticLabel: label,
            image: MemoryImage(photo.local!.bytes),
          )
        : StoredPhoto(path: photo.remote!.storagePath, semanticLabel: label);
    final state = photo.state;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        image,
        if (state == PhotoUploadState.uploading)
          Positioned.fill(
            child: _Overlay(
              child: Semantics(
                liveRegion: true,
                label: l10n.memoryPhotoUploading,
                child: Icon(
                  AtchaIcons.sending,
                  color: colors.textOnInverse,
                  size: AtchaIcons.size,
                ),
              ),
            ),
          ),
        if (state == PhotoUploadState.failed)
          Positioned.fill(
            child: AtchaPressable(
              onPressed: onRetry,
              semanticLabel:
                  '${l10n.memoryPhotoFailed}. ${l10n.memoryPhotoRetry}',
              excludeChildSemantics: true,
              builder: (context, _) => _Overlay(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AtchaIcons.retry,
                      color: colors.textOnInverse,
                      size: AtchaIcons.size,
                    ),
                    const SizedBox(height: AtchaSpace.xs),
                    Text(
                      l10n.memoryPhotoRetry,
                      textAlign: TextAlign.center,
                      style: context.type.caption.copyWith(
                        color: colors.textOnInverse,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (onRemove != null && state != PhotoUploadState.uploading)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: AtchaPressable(
              onPressed: onRemove,
              semanticLabel: l10n.memoryRemovePhoto,
              builder: (context, _) => Center(
                child: Container(
                  width: AtchaSpace.xl,
                  height: AtchaSpace.xl,
                  decoration: BoxDecoration(
                    color: colors.surfaceInverse.withValues(alpha: 0.72),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    AtchaIcons.close,
                    size: AtchaIcons.sizeSmall,
                    color: colors.textOnInverse,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AtchaRadius.mdAll,
    child: ColoredBox(
      color: context.colors.surfaceInverse.withValues(alpha: 0.55),
      child: Center(child: child),
    ),
  );
}

/// The empty tile that opens the picker.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.memoryAddPhoto,
      excludeChildSemantics: true,
      builder: (context, state) => AspectRatio(
        aspectRatio: 1,
        child: AnimatedContainer(
          duration: context.motion.fast,
          decoration: BoxDecoration(
            color: state.highlighted
                ? Color.alphaBlend(colors.pressOverlay, colors.surfaceSecondary)
                : colors.surfaceSecondary,
            borderRadius: AtchaRadius.mdAll,
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Center(
            child: Icon(
              AtchaIcons.addPhoto,
              size: AtchaIcons.size,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
