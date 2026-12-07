import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../memory_providers.dart';
import 'memory_cover.dart';

/// A stored photo, shown through a short-lived signed URL as a print with
/// rounded corners. While the URL is being signed, or when it fails, the
/// print is a blank kraft sheet.
class StoredPhoto extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    final print = AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(color: Color(0x4D14020A), offset: Offset(0, 2)),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: MemoryCoverImage(path: path),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: onPressed == null
          ? ExcludeSemantics(child: print)
          : AtchaPressable(
              onPressed: onPressed,
              semanticLabel: semanticLabel,
              excludeChildSemantics: true,
              borderRadius: radius,
              builder: (context, _) => print,
            ),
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
    final at = context.at;
    final label = l10n.memoryPhotoOf(index + 1);
    final radius = BorderRadius.circular(14);
    final Widget image = Semantics(
      image: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(color: Color(0x4D14020A), offset: Offset(0, 2)),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: SizedBox.expand(
            child: photo.isLocal
                ? Image.memory(
                    photo.local!.bytes,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stack) =>
                        ColoredBox(color: at.hue(AtHue.kraft).felt),
                  )
                : MemoryCoverImage(path: photo.remote!.storagePath),
          ),
        ),
      ),
    );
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
                child: const AtchaSpinner(size: 22, color: Color(0xFFFFEFE4)),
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
              borderRadius: radius,
              builder: (context, _) => _Overlay(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AtIcon(
                      AtIcons.shuffle,
                      size: 22,
                      color: Color(0xFFFFEFE4),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.memoryPhotoRetry,
                      textAlign: TextAlign.center,
                      style: AtType.cap.copyWith(
                        color: const Color(0xFFFFEFE4),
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
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: at.ink.withValues(alpha: 0.78),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: AtIcon(
                      AtIcons.close,
                      size: 14,
                      color: Color(0xFFFFEFE4),
                    ),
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
    borderRadius: BorderRadius.circular(14),
    child: ColoredBox(
      color: const Color(0x8C14020A),
      child: Center(child: child),
    ),
  );
}

/// The tile after the photos that opens the picker again: a stitched square
/// on the paper with a plus.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _PaperPick(
    onPressed: onPressed,
    child: (at, highlighted) => AtIcon(
      AtIcons.plus,
      size: 26,
      color: highlighted ? at.ink : at.ink2,
    ),
  );
}

/// The memory's first photo, before there is one: a wide stitched well on
/// the paper with a paper-cut camera, the whole of it one target.
class AddPhotoWell extends StatelessWidget {
  const AddPhotoWell({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _PaperPick(
    aspectRatio: 16 / 9,
    onPressed: onPressed,
    child: (at, highlighted) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AtObject('camera', AtHue.kraft, size: 56),
        const SizedBox(height: 14),
        Text(
          context.l10n.memoryAddPhoto,
          style: AtType.rowTitle.copyWith(color: at.ink),
        ),
      ],
    ),
  );
}

/// A stitched, tinted square on the paper that opens the photo picker.
class _PaperPick extends StatelessWidget {
  const _PaperPick({
    required this.onPressed,
    required this.child,
    this.aspectRatio = 1,
  });

  final VoidCallback? onPressed;
  final Widget Function(AtColors at, bool highlighted) child;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final radius = BorderRadius.circular(14);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: context.l10n.memoryAddPhoto,
      excludeChildSemantics: true,
      borderRadius: radius,
      builder: (context, state) => AspectRatio(
        aspectRatio: aspectRatio,
        child: Opacity(
          opacity: onPressed == null ? .5 : 1,
          child: CustomPaint(
            foregroundPainter: AtStitchPainter(
              color: at.ink.withValues(alpha: .28),
              radius: 10,
              inset: 5,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: at.hue(AtHue.kraft).paper.withValues(
                  alpha: state.highlighted ? .9 : .6,
                ),
                borderRadius: radius,
              ),
              child: Center(child: child(at, state.highlighted)),
            ),
          ),
        ),
      ),
    );
  }
}
