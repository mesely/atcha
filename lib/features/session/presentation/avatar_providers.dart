import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/avatar_repository.dart';
import 'session_controller.dart';

/// A signed URL for an avatar object (`<user id>/<name>.jpg`). Signed URLs
/// live an hour; the result is kept for 45 minutes, then fetched again.
final avatarUrlProvider = FutureProvider.autoDispose.family<String, String>((
  ref,
  path,
) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 45), link.close);
  ref.onDispose(timer.cancel);
  return ref.watch(avatarRepositoryProvider).signedUrl(path);
});

/// Avatars are drawn at most ~80 logical px (×3 on dense screens): decode
/// them at that width, never at the photo's own size.
const avatarDecodeWidth = 240;

/// The photo for an avatar path, or null when there is none (yet): while
/// the URL loads, when it fails, or when no photo is set. Callers show the
/// initial instead, so a missing photo never shows as an error.
final avatarImageProvider = Provider.autoDispose
    .family<ImageProvider?, String?>((ref, path) {
      if (path == null || path.isEmpty) return null;
      final url = ref.watch(avatarUrlProvider(path)).value;
      return url == null
          ? null
          : ResizeImage(
              NetworkImage(url),
              width: avatarDecodeWidth,
              policy: ResizeImagePolicy.fit,
            );
    });

/// Your own photo, from the session snapshot.
final myAvatarImageProvider = Provider.autoDispose<ImageProvider?>((ref) {
  final path = ref.watch(sessionProvider).value?.avatarPath;
  return ref.watch(avatarImageProvider(path));
});

/// Your partner's photo, from the session snapshot (null when solo).
final partnerAvatarImageProvider = Provider.autoDispose<ImageProvider?>((ref) {
  final path = ref.watch(sessionProvider).value?.partner?.avatarPath;
  return ref.watch(avatarImageProvider(path));
});
