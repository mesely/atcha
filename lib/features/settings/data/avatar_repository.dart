import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../memories/data/photo_processor.dart';

/// The private bucket profile photos live in.
const avatarsBucket = 'avatars';

/// The bucket's size limit.
const maxAvatarBytes = 2 * 1024 * 1024;

/// Longest side worth keeping for an avatar (shown at most ~120 pt).
const avatarTargetSide = 512;

/// The only shape `profiles.avatar_path` and the storage policy accept:
/// `<own user id>/<8–64 safe characters>.(jpg|jpeg|png|webp)`.
bool isAvatarPath(String path, String userId) => RegExp(
  '^${RegExp.escape(userId)}/[A-Za-z0-9_-]{8,64}\\.(jpg|jpeg|png|webp)\$',
).hasMatch(path);

/// Profile photos. The flow (see docs/architecture.md):
///  1. the caller re-encodes the picked image and strips its metadata
///     ([PhotoProcessor], ideally at [avatarTargetSide]);
///  2. [setAvatar] uploads it to `avatars/<uid>/<random>.jpg` and points
///     `profiles.avatar_path` at it (a whitelisted direct column write);
///  3. the server queues the previous object for deletion.
/// The partner reads it through [signedUrl]; nobody else can.
abstract interface class AvatarRepository {
  /// Uploads [photo] as the caller's avatar and returns its storage path.
  Future<String> setAvatar(ProcessedPhoto photo);

  /// Removes the avatar; the server queues the object for deletion.
  Future<void> clearAvatar();

  /// A short-lived URL for an avatar path (yours or your partner's).
  Future<String> signedUrl(String path);
}

class SupabaseAvatarRepository implements AvatarRepository {
  SupabaseAvatarRepository(this._client);

  final SupabaseClient _client;

  /// Signed URLs stay valid this long; the UI caches them for less.
  static const signedUrlLifetime = Duration(hours: 1);

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw const AuthFailure(AuthFailureKind.sessionExpired);
    }
    return id;
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<String> setAvatar(ProcessedPhoto photo) async {
    // Like the photo processor itself, an oversized photo is a
    // [PhotoProcessingException], not a backend failure.
    if (photo.bytes.length > maxAvatarBytes) {
      throw const PhotoProcessingException(PhotoProblem.tooLarge);
    }
    return _upload(photo);
  }

  Future<String> _upload(ProcessedPhoto photo) => _guard(() async {
    final uid = _uid;
    final path = '$uid/${const Uuid().v4().replaceAll('-', '')}.jpg';
    final bucket = _client.storage.from(avatarsBucket);
    await bucket.uploadBinary(
      path,
      photo.bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    try {
      await _client
          .from('profiles')
          .update({'avatar_path': path})
          .eq('id', uid);
    } on Object {
      // The profile refused it: don't leave the upload behind.
      try {
        await bucket.remove([path]);
      } on Object {
        // An orphaned object in the owner's own folder grants nothing.
      }
      rethrow;
    }
    return path;
  });

  @override
  Future<void> clearAvatar() => _guard(() async {
    await _client.from('profiles').update({'avatar_path': null}).eq('id', _uid);
  });

  @override
  Future<String> signedUrl(String path) => _guard(
    () => _client.storage
        .from(avatarsBucket)
        .createSignedUrl(path, signedUrlLifetime.inSeconds),
  );
}

final avatarRepositoryProvider = Provider<AvatarRepository>(
  (ref) => SupabaseAvatarRepository(ref.watch(supabaseClientProvider)),
);
