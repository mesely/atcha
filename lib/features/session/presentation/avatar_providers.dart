import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../memories/data/stored_photo_image.dart';
import '../../settings/data/avatar_repository.dart';
import 'session_controller.dart';

/// A signed URL for an avatar object (`<user id>/<name>.jpg`). Signed URLs
/// live an hour; the result is kept for 45 minutes, then fetched again.
final avatarUrlProvider = FutureProvider.autoDispose.family<String, String>((
  ref,
  path,
) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 45), () {
    link.close();
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);
  return ref.watch(avatarRepositoryProvider).signedUrl(path);
});

/// Avatars are drawn at most ~80 logical px (×3 on dense screens): decode
/// them at that width, never at the photo's own size.
const avatarDecodeWidth = 240;

/// The photo for an avatar path, or null when there is none set. It is a
/// [StoredPhotoImage]: found again by *path* (an avatar's file name is
/// random and never rewritten), read from the phone's disk when it has been
/// seen before, and only fetched (one signed link, one download) when it has
/// not. So after the first time a face appears with the first frame instead of
/// waiting for a link and a download on every start. While it loads, callers
/// show the initial.
final avatarImageProvider = Provider.autoDispose
    .family<ImageProvider?, String?>((ref, path) {
      if (path == null || path.isEmpty) return null;
      final repo = ref.read(avatarRepositoryProvider);
      return StoredPhotoImage(
        path,
        sign: () => repo.signedUrl(path),
        width: avatarDecodeWidth,
      );
    });

/// Starts both faces loading as soon as the (cached) session names them, so
/// the photos are decoded and in memory before the first screen asks. Watched
/// once at the app root.
final avatarWarmupProvider = Provider<void>((ref) {
  for (final image in [
    ref.watch(myAvatarImageProvider),
    ref.watch(partnerAvatarImageProvider),
  ]) {
    if (image == null) continue;
    final stream = image.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (_, _) => stream.removeListener(listener),
      onError: (_, _) => stream.removeListener(listener),
    );
    stream.addListener(listener);
  }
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

/// Uses the authenticated user's or partner's database photo; never a hardcoded name.
class SessionAvatar extends ConsumerWidget {
  const SessionAvatar({
    super.key,
    this.initial,
    this.role = AvatarRole.you,
    this.size = 40,
    this.waiting = false,
    this.breathe = false,
    this.image,
    this.gapColor,
    this.semanticLabel,
  });
  final String? initial;
  final AvatarRole role;
  final double size;
  final bool waiting, breathe;
  final ImageProvider? image;
  final Color? gapColor;
  final String? semanticLabel;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final partner = role == AvatarRole.partner;
    final photo =
        image ??
        ref.watch(partner ? partnerAvatarImageProvider : myAvatarImageProvider);
    final name = partner ? session?.partner?.firstName : session?.me.firstName;
    return Avatar(
      initial: name ?? initial,
      role: role,
      size: size,
      image: photo,
      waiting: photo == null && waiting,
      breathe: photo == null && breathe,
      gapColor: gapColor,
      semanticLabel: semanticLabel,
    );
  }
}
