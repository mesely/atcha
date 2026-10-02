import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/memory.dart';
import '../memory_providers.dart';
import 'memory_tile.dart';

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
    final url = ref.watch(photoUrlProvider(path));
    return MediaTile(
      semanticLabel: semanticLabel,
      aspectRatio: aspectRatio,
      loading: url.isLoading && !url.hasValue,
      image: url.value == null ? null : NetworkImage(url.value!),
      onPressed: onPressed,
    );
  }
}

/// One photo in the editor: stored or local, with its upload state (queued,
/// uploading, failed with a retry) and a remove control. Fills its box.
class EditorPhotoTile extends StatelessWidget {
  const EditorPhotoTile({
    super.key,
    required this.photo,
    required this.index,
    required this.onRemove,
    required this.onRetry,
    this.saving = false,
  });

  final EditorPhoto photo;
  final int index;
  final VoidCallback? onRemove;
  final VoidCallback? onRetry;

  /// A save is running: queued photos say so.
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final label = l10n.memoryPhotoOf(index + 1);
    final Widget image = photo.isLocal
        ? Image.memory(
            photo.local!.bytes,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => ColoredBox(color: colors.wine800),
          )
        : MemoryPhotoImage(path: photo.remote!.storagePath);
    final state = photo.state;
    return Semantics(
      label: label,
      image: true,
      child: ClipRRect(
        borderRadius: AtchaRadius.mdAll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(child: image),
            if (state == PhotoUploadState.pending && saving)
              PositionedDirectional(
                start: AtchaSpace.sm,
                bottom: AtchaSpace.sm,
                child: _Pill(
                  icon: AtchaIcons.waiting,
                  text: l10n.memoryPhotoQueued,
                ),
              ),
            if (state == PhotoUploadState.uploading)
              Positioned.fill(
                child: _Overlay(
                  child: Semantics(
                    liveRegion: true,
                    label: l10n.memoryPhotoUploading,
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AtchaSpinner(),
                          const SizedBox(height: AtchaSpace.sm),
                          Text(
                            l10n.memoryPhotoUploading,
                            style: context.type.caption.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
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
                          color: colors.terracotta,
                          size: AtchaIcons.size,
                        ),
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          l10n.memoryPhotoFailed,
                          textAlign: TextAlign.center,
                          style: context.type.caption.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          l10n.memoryPhotoRetry,
                          textAlign: TextAlign.center,
                          style: context.type.caption.copyWith(
                            color: colors.textSecondary,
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
                  borderRadius: AtchaRadius.pillAll,
                  builder: (context, _) => Center(
                    child: GlassSurface(
                      borderRadius: AtchaRadius.pillAll,
                      blur: 12,
                      child: SizedBox.square(
                        dimension: AtchaSpace.xl + AtchaSpace.xxs,
                        child: Icon(
                          AtchaIcons.close,
                          size: AtchaIcons.sizeSmall,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => GlassSurface(
    borderRadius: AtchaRadius.pillAll,
    blur: 12,
    padding: const EdgeInsets.symmetric(
      horizontal: AtchaSpace.sm,
      vertical: AtchaSpace.xs,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: AtchaIcons.sizeSmall,
          color: context.colors.textPrimary,
        ),
        const SizedBox(width: AtchaSpace.xs),
        Text(
          text,
          style: context.type.caption.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
      ],
    ),
  );
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.wine950.withValues(alpha: 0.62),
    child: Center(child: child),
  );
}

/// The tile that opens the picker. With no photos yet it is a generous
/// invitation (a camera, a line about privacy); beside photos, a slim tile
/// at the end of the strip.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({super.key, required this.onPressed, this.large = false});

  final VoidCallback? onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final radius = large ? AtchaRadius.lgAll : AtchaRadius.mdAll;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.memoryAddPhoto,
      excludeChildSemantics: true,
      borderRadius: radius,
      pressScale: context.motion.pressScaleSubtle,
      haptic: AtchaHaptic.selection,
      builder: (context, state) => CustomPaint(
        foregroundPainter: _DashedBorder(
          color: state.highlighted ? colors.textSecondary : colors.textTertiary,
          radius: large ? AtchaRadius.lg : AtchaRadius.md,
        ),
        child: AnimatedContainer(
          duration: context.motion.fast,
          decoration: BoxDecoration(
            color: state.highlighted
                ? Color.alphaBlend(colors.pressOverlay, colors.glass)
                : colors.glass,
            borderRadius: radius,
          ),
          padding: EdgeInsets.all(large ? AtchaSpace.lg : AtchaSpace.sm),
          child: large
              ? Row(
                  children: [
                    const ArtObject(AtchaObject.camera),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.memoryAddPhoto,
                            style: context.type.headline.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AtchaSpace.xs),
                          Text(
                            l10n.memoryAddPhotoHint(
                              MemoryRules.photosPerMemory,
                            ),
                            style: context.type.footnote.copyWith(
                              color: colors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AtchaIcons.addPhoto,
                        size: AtchaIcons.sizeLarge,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        l10n.memoryAddPhoto,
                        textAlign: TextAlign.center,
                        style: context.type.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(0.6);
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color || old.radius != radius;
}
