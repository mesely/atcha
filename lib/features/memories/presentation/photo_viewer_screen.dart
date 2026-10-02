import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../design/design.dart';
import '../../us/presentation/us_providers.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';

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
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    _controller = PageController(initialPage: widget.index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memoryAsync = ref.watch(memoryProvider(widget.memoryId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: memoryAsync.when(
        data: (memory) {
          if (memory.photos.isEmpty) {
            return const Center(child: Text('No photos'));
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemCount: memory.photos.length,
                itemBuilder: (context, index) {
                  return _PhotoPage(photo: memory.photos[index]);
                },
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + AtchaSpace.sm,
                left: AtchaSpace.md,
                right: AtchaSpace.md,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AtchaIconButton(
                      icon: AtchaIcons.close,
                      onPressed: () => context.pop(),
                      style: AtchaIconButtonStyle.glass,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AtchaSpace.md,
                        vertical: AtchaSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: AtchaRadius.pillAll,
                      ),
                      child: Text(
                        '${_currentIndex + 1} / ${memory.photos.length}',
                        style: context.type.bodyStrong.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        error: (error, _) => Center(
          child: ErrorState(
            onRetry: () => ref.invalidate(memoryProvider(widget.memoryId)),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _PhotoPage extends ConsumerWidget {
  const _PhotoPage({required this.photo});

  final MemoryPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final urlAsync = ref.watch(photoUrlProvider(photo.storagePath));

    return urlAsync.when(
      data: (url) => InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: CircularProgressIndicator(color: Colors.white24),
            );
          },
        ),
      ),
      error: (_, __) => const Center(
        child: Icon(Icons.error_outline, color: Colors.white),
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(color: Colors.white24),
      ),
    );
  }
}
