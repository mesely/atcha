import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../data/stored_photo_image.dart';
import '../memory_providers.dart';

/// The Hero tag a stored photo flies under (gallery tile → detail →
/// viewer). One photo id appears at most once per route.
Object memoryPhotoHeroTag(String photoId) => 'memory-photo:$photoId';

/// A stored photo that fills its box (cover crop), shown through a
/// short-lived signed URL. While it signs or loads, and when signing fails,
/// a quiet wine gradient holds the place.
class MemoryCoverImage extends ConsumerWidget {
  const MemoryCoverImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.placeholderIcon = true,
  });

  final String path;
  final BoxFit fit;
  final Alignment alignment;

  /// Shows a small photo glyph on the placeholder when signing failed.
  final bool placeholderIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(storedPhotoProvider(path));
    return LayoutBuilder(
      builder: (context, bounds) => Image(
        image: ResizeImage(
          photo,
          width: photoDecodeWidth(
            bounds.maxWidth.isFinite ? bounds.maxWidth : 400,
            MediaQuery.devicePixelRatioOf(context),
          ),
          policy: ResizeImagePolicy.fit,
        ),
        fit: fit,
        alignment: alignment,
        width: double.infinity,
        height: double.infinity,
        excludeFromSemantics: true,
        gaplessPlayback: true,
        // Already in memory: no placeholder frame at all on the way back.
        frameBuilder: (context, child, frame, sync) =>
            sync || frame != null ? child : const _Placeholder(icon: false),
        errorBuilder: (context, _, _) => _Placeholder(icon: placeholderIcon),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon});

  final bool icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.raisedGradient.colors,
        ),
      ),
      child: icon
          ? Center(
              child: Icon(
                AtchaIcons.gallery,
                size: AtchaIcons.size,
                color: colors.textTertiary,
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
