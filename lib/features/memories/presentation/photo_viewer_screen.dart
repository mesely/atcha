import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'widgets/memory_cover.dart';

/// The photos of one memory, full screen on the deepest wine: swipe between
/// them, pinch or double-tap to zoom. A counter and the memory's title sit
/// in glass; tapping the photo hides and shows them. Photos load through
/// short-lived signed URLs, like everywhere else.
/// The viewer is a dark room for the photo in every look: the wine tokens,
/// whatever look the rest of the app wears.
final ThemeData _darkRoom = buildAtchaTheme();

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
  late final PageController _pages = PageController(
    initialPage: widget.index < 0 ? 0 : widget.index,
  );
  late int _current = widget.index < 0 ? 0 : widget.index;
  bool _chrome = true;
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final async = ref.watch(memoryProvider(widget.memoryId));
    final memory = async.value;

    Widget body;
    if (memory == null) {
      final failure = async.hasError ? mapError(async.error!) : null;
      body = failure != null && !async.isLoading
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AtchaSpace.gutter),
                child: failure == const BackendFailure(BackendCode.notFound)
                    ? EmptyState(
                        title: l10n.memoryNotFoundTitle,
                        motif: AtchaStateKind.missing,
                        message: l10n.memoryNotFoundBody,
                        centered: true,
                      )
                    : ErrorState(
                        title: l10n.memoryLoadErrorTitle,
                        message: failure.message(l10n),
                        onRetry: () =>
                            ref.invalidate(memoryProvider(widget.memoryId)),
                      ),
              ),
            )
          : const Center(child: AtchaSpinner(size: 24));
    } else if (memory.photos.isEmpty) {
      body = const SizedBox.expand();
    } else {
      final photos = memory.photos;
      final current = _current.clamp(0, photos.length - 1);
      body = Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pages,
              physics: _zoomed
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: photos.length,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() {
                  _current = i;
                  _zoomed = false;
                });
              },
              itemBuilder: (context, i) => _Page(
                photo: photos[i],
                // Only the photo on screen flies back to its print.
                hero: i == current,
                label: l10n.memoryViewerPhotoLabel(i + 1, photos.length),
                onTap: () => setState(() => _chrome = !_chrome),
                onZoomed: (z) {
                  if (z != _zoomed) setState(() => _zoomed = z);
                },
              ),
            ),
          ),
          _Chrome(
            visible: _chrome,
            memory: memory,
            index: current,
            total: photos.length,
          ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      // The viewer is a dark room for the photo in every theme.
      child: Theme(
        data: _darkRoom,
        child: PhotoScope(
          child: Scaffold(
            backgroundColor: colors.photoScrim(1),
            body: memory == null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      body,
                      const Positioned(
                        left: 0,
                        top: 0,
                        child: SafeArea(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: _CloseButton(),
                          ),
                        ),
                      ),
                    ],
                  )
                : body,
          ),
        ),
      ),
    );
  }
}

class _Page extends ConsumerWidget {
  const _Page({
    required this.photo,
    required this.hero,
    required this.label,
    required this.onTap,
    required this.onZoomed,
  });

  final MemoryPhoto photo;
  final bool hero;
  final String label;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final image = ref.watch(storedPhotoProvider(photo.storagePath));
    final placeholder = Center(
      child: AspectRatio(
        aspectRatio: photo.aspectRatio,
        child: hero
            ? Hero(
                tag: memoryPhotoHeroTag(photo.id),
                child: MemoryCoverImage(path: photo.storagePath),
              )
            : MemoryCoverImage(path: photo.storagePath),
      ),
    );
    return Semantics(
      image: true,
      label: label,
      child: PhotoView(
        imageProvider: image,
        backgroundDecoration: BoxDecoration(color: colors.photoScrim(1)),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 3,
        initialScale: PhotoViewComputedScale.contained,
        heroAttributes: hero
            ? PhotoViewHeroAttributes(tag: memoryPhotoHeroTag(photo.id))
            : null,
        gaplessPlayback: true,
        loadingBuilder: (context, _) => placeholder,
        errorBuilder: (context, _, _) => placeholder,
        onTapUp: (context, _, _) => onTap(),
        scaleStateChangedCallback: (state) =>
            onZoomed(state != PhotoViewScaleState.initial),
      ),
    );
  }
}

/// Close and the counter on top, the memory's title and day at the bottom,
/// on soft wine gradients so they read over any photo.
class _Chrome extends StatelessWidget {
  const _Chrome({
    required this.visible,
    required this.memory,
    required this.index,
    required this.total,
  });

  final bool visible;
  final Memory memory;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final meta = [
      DateFormat.yMMMMd(locale).format(memory.happenedOn),
      ?memory.locationLabel,
    ].join('  ·  ');
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: context.motion.base,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.photoScrim(0.7), colors.photoScrim(0)],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AtchaSpace.md,
                      AtchaSpace.xs,
                      AtchaSpace.md,
                      AtchaSpace.x2l,
                    ),
                    child: Row(
                      children: [
                        const _CloseButton(),
                        const Spacer(),
                        if (total > 1)
                          Semantics(
                            liveRegion: true,
                            label: l10n.memoryViewerPhotoLabel(
                              index + 1,
                              total,
                            ),
                            excludeSemantics: true,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x38FFEFE4),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.memoryViewerCounter(index + 1, total),
                                style: AtType.cap.copyWith(
                                  color: const Color(0xFFFFEFE4),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        const Spacer(),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [colors.photoScrim(0.85), colors.photoScrim(0)],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AtchaSpace.gutter,
                      AtchaSpace.x3l,
                      AtchaSpace.gutter,
                      AtchaSpace.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          memory.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AtType.lead.copyWith(
                            color: const Color(0xFFFFEFE4),
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          meta,
                          style: AtType.small.copyWith(
                            color: const Color(0xD9FFEFE4),
                          ),
                        ),
                        if (total > 1) ...[
                          const SizedBox(height: AtchaSpace.md),
                          _Dots(index: index, total: total),
                        ],
                      ],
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

/// Where you are in the set: thin segments, the current one lit.
class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: AtchaSpace.xs),
            AnimatedContainer(
              duration: context.motion.base,
              curve: context.motion.snapCurve,
              width: i == index ? 22 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == index
                    ? const Color(0xFFFFEFE4)
                    : const Color(0x47FFEFE4),
                borderRadius: AtchaRadius.pillAll,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The viewer's way out: the board's round close button.
class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) => AtIconButton(
    AtIcons.close,
    semanticLabel: context.l10n.commonClose,
    onPressed: () => Navigator.of(context).maybePop(),
  );
}
