import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'memory_visuals.dart';

/// The photos of one memory, full screen on deep wine: pinch to zoom,
/// swipe between them, drag down (or the close circle) to leave. Each photo
/// flies in from the tile it was opened from. Photos load through
/// short-lived signed URLs only ([photoUrlProvider]).
class PhotoViewerScreen extends ConsumerStatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.memoryId,
    required this.index,
  });

  final String memoryId;
  final int index;

  @override
  ConsumerState<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends ConsumerState<PhotoViewerScreen> {
  late final PageController _pages = PageController(initialPage: widget.index);
  late int _current = widget.index;
  bool _zoomed = false;
  bool _chrome = true;
  double _drag = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  void _onDragUpdate(DragUpdateDetails d) =>
      setState(() => _drag = (_drag + d.delta.dy).clamp(-400.0, 600.0));

  void _onDragEnd(DragEndDetails d) {
    final fast = (d.primaryVelocity ?? 0).abs() > 700;
    if (_drag.abs() > 120 || fast) {
      _close();
    } else {
      setState(() => _drag = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final async = ref.watch(memoryProvider(widget.memoryId));
    final memory = async.value;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final fade = (1 - _drag.abs() / 500).clamp(0.0, 1.0);

    Widget body;
    if (memory == null) {
      body = async.hasError && !async.isLoading
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AtchaSpace.gutter),
                child: ErrorState(
                  title: l10n.memoryLoadErrorTitle,
                  message: mapError(async.error!).message(l10n),
                  onRetry: () =>
                      ref.invalidate(memoryProvider(widget.memoryId)),
                ),
              ),
            )
          : const Center(child: AtchaSpinner());
    } else {
      final photos = memory.photos;
      body = photos.isEmpty
          ? const SizedBox.expand()
          : GestureDetector(
              onVerticalDragUpdate: _zoomed ? null : _onDragUpdate,
              onVerticalDragEnd: _zoomed ? null : _onDragEnd,
              onTap: () => setState(() => _chrome = !_chrome),
              child: Transform.translate(
                offset: Offset(0, _drag),
                child: PhotoViewGestureDetectorScope(
                  axis: Axis.horizontal,
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: photos.length,
                    physics: _zoomed
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),
                    onPageChanged: (i) {
                      AtchaHaptics.selection();
                      setState(() {
                        _current = i;
                        _zoomed = false;
                      });
                    },
                    itemBuilder: (context, i) => _ViewerPage(
                      memory: memory,
                      index: i,
                      onZoom: (zoomed) {
                        if (zoomed != _zoomed) {
                          setState(() => _zoomed = zoomed);
                        }
                      },
                    ),
                  ),
                ),
              ),
            );
    }

    final total = memory?.photos.length ?? 0;
    final shown = _chrome && _drag == 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.wine950.withValues(alpha: fade),
        body: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _close,
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                _pages.nextPage(
                  duration: context.motion.base,
                  curve: context.motion.curve,
                ),
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                _pages.previousPage(
                  duration: context.motion.base,
                  curve: context.motion.curve,
                ),
          },
          child: Focus(
            autofocus: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                body,
                PositionedDirectional(
                  top: top + AtchaSpace.xs,
                  start: AtchaSpace.md,
                  end: AtchaSpace.md,
                  child: AnimatedOpacity(
                    opacity: shown ? 1 : 0,
                    duration: context.motion.fast,
                    child: IgnorePointer(
                      ignoring: !shown,
                      child: Row(
                        children: [
                          AtchaBackButton(
                            close: true,
                            semanticLabel: l10n.commonClose,
                            onPressed: _close,
                          ),
                          const Spacer(),
                          if (total > 1)
                            Semantics(
                              liveRegion: true,
                              label: l10n.photoViewerLabel(_current + 1, total),
                              child: ExcludeSemantics(
                                child: GlassSurface(
                                  borderRadius: AtchaRadius.pillAll,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AtchaSpace.md,
                                    vertical: AtchaSpace.sm,
                                  ),
                                  child: Text(
                                    l10n.photoViewerCounter(
                                      _current + 1,
                                      total,
                                    ),
                                    style: context.type
                                        .tabular(context.type.subhead)
                                        .copyWith(color: colors.textPrimary),
                                  ),
                                ),
                              ),
                            ),
                          const Spacer(),
                          const SizedBox(width: AtchaSpace.minTarget),
                        ],
                      ),
                    ),
                  ),
                ),
                if (memory != null && memory.title.isNotEmpty)
                  PositionedDirectional(
                    start: AtchaSpace.gutter,
                    end: AtchaSpace.gutter,
                    bottom: bottom + AtchaSpace.xl,
                    child: AnimatedOpacity(
                      opacity: shown ? 1 : 0,
                      duration: context.motion.fast,
                      child: IgnorePointer(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              memory.title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.headline.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AtchaSpace.xxs),
                            Text(
                              memoryDay(context, memory.happenedOn),
                              style: context.type.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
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

/// One photo: zoomable once its signed URL is ready, a spinner until then.
class _ViewerPage extends ConsumerWidget {
  const _ViewerPage({
    required this.memory,
    required this.index,
    required this.onZoom,
  });

  final Memory memory;
  final int index;
  final ValueChanged<bool> onZoom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final photo = memory.photos[index];
    final url = ref.watch(photoUrlProvider(photo.storagePath));
    final label = l10n.photoViewerLabel(index + 1, memory.photos.length);
    final tag = memoryPhotoHeroTag(memory.id, index);
    final link = url.value;
    if (link == null) {
      return Semantics(
        label: label,
        image: true,
        child: Center(
          child: url.hasError
              ? Icon(
                  AtchaIcons.imageMissing,
                  size: AtchaIcons.sizeLarge,
                  color: context.colors.textTertiary,
                )
              : const AtchaSpinner(),
        ),
      );
    }
    return PhotoView(
      imageProvider: NetworkImage(link),
      semanticLabel: label,
      heroAttributes: PhotoViewHeroAttributes(tag: tag),
      backgroundDecoration: const BoxDecoration(color: Colors.transparent),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 3,
      initialScale: PhotoViewComputedScale.contained,
      filterQuality: FilterQuality.medium,
      loadingBuilder: (context, _) => const Center(child: AtchaSpinner()),
      errorBuilder: (context, _, _) => Center(
        child: Icon(
          AtchaIcons.imageMissing,
          size: AtchaIcons.sizeLarge,
          color: context.colors.textTertiary,
        ),
      ),
      scaleStateChangedCallback: (s) =>
          onZoom(s != PhotoViewScaleState.initial),
    );
  }
}
