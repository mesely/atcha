import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// A stored photo (memory, chat) keyed by its storage path, not by its
/// signed URL. Signed URLs change every time they are signed, so a URL-keyed
/// image is fetched and decoded again after every re-sign or rebuild; this
/// one is found again in Flutter's image cache by path, and its bytes are
/// kept in the app's cache directory, so going back and forth between
/// screens shows the photo at once instead of reloading it.
@immutable
class StoredPhotoImage extends ImageProvider<StoredPhotoImage> {
  const StoredPhotoImage(this.path, {required this.sign, this.width});

  /// `<couple>/<memory>/<file>.jpg` in the private bucket.
  final String path;

  /// Signs [path] when the bytes are not on disk yet (never part of the key).
  final Future<String> Function() sign;

  /// Decode at most this many pixels wide (see [photoDecodeWidth]); null
  /// decodes the full photo (the zoomable viewer).
  final int? width;

  /// The same photo, decoded for a [logicalWidth] wide slot.
  StoredPhotoImage sized(double logicalWidth, double devicePixelRatio) =>
      StoredPhotoImage(
        path,
        sign: sign,
        width: photoDecodeWidth(logicalWidth, devicePixelRatio),
      );

  @override
  Future<StoredPhotoImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    StoredPhotoImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _load(key, decode),
    scale: 1,
    debugLabel: path,
  );

  Future<ui.Codec> _load(
    StoredPhotoImage key,
    ImageDecoderCallback decode,
  ) async {
    try {
      final bytes = await StoredPhotoCache.instance.bytes(path, sign);
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final max = width;
      if (max == null) return await decode(buffer);
      return await decode(
        buffer,
        getTargetSize: (w, h) => w > max
            ? ui.TargetImageSize(width: max)
            : ui.TargetImageSize(width: w, height: h),
      );
    } catch (_) {
      // The image cache keeps a failed load as pending forever (it only
      // listens for images), so one network or signing hiccup would leave
      // this photo blank until the app restarts. Like NetworkImage, drop the
      // failed entry so the next build tries again.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is StoredPhotoImage && other.path == path && other.width == width;

  @override
  int get hashCode => Object.hash(path, width);

  @override
  String toString() => 'StoredPhotoImage($path, $width)';
}

/// The bytes of stored photos on disk, in the app's cache directory (the OS
/// may clear it; nothing here is the only copy). Never SharedPreferences.
class StoredPhotoCache {
  StoredPhotoCache._();

  static final instance = StoredPhotoCache._();

  /// About this many photos stay on disk; the oldest go first.
  static const maxFiles = 400;

  Directory? _dir;
  bool _pruned = false;
  final _inFlight = <String, Future<Uint8List>>{};

  Future<Directory?> _directory() async {
    if (_dir != null) return _dir;
    // Widget tests run on fake time: no plugin or disk round trips there.
    if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
    try {
      final base = await getApplicationCacheDirectory();
      _dir = await Directory('${base.path}/atcha_photos')
          .create(recursive: true);
    } on Object {
      // No disk (tests, a platform without the plugin): memory only.
      return null;
    }
    return _dir;
  }

  String _name(String path) =>
      '${path.replaceAll(RegExp('[^A-Za-z0-9._-]'), '_')}.bin';

  /// One download per path at a time. (The cleanup must not return the
  /// removed future: whenComplete would then wait for itself, forever.)
  Future<Uint8List> bytes(String path, Future<String> Function() sign) =>
      _inFlight[path] ??= _bytes(path, sign).whenComplete(() {
        _inFlight.remove(path);
      });

  Future<Uint8List> _bytes(String path, Future<String> Function() sign) async {
    final dir = await _directory();
    final file = dir == null ? null : File('${dir.path}/${_name(path)}');
    if (file != null && file.existsSync()) {
      try {
        final cached = await file.readAsBytes();
        if (cached.isNotEmpty) return cached;
      } on Object {
        // Unreadable: fetch again below.
      }
    }
    var response = await http.get(Uri.parse(await sign()));
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      // A link signed a moment too early (token refresh on resume) or a
      // dropped connection: sign once more before giving up.
      response = await http.get(Uri.parse(await sign()));
    }
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw StateError('photo ${response.statusCode}');
    }
    if (file != null) {
      try {
        final tmp = File('${file.path}.tmp');
        await tmp.writeAsBytes(response.bodyBytes, flush: true);
        await tmp.rename(file.path);
        unawaited(_prune(dir!));
      } on Object {
        // A full disk only costs a refetch next time.
      }
    }
    return response.bodyBytes;
  }

  Future<void> _prune(Directory dir) async {
    if (_pruned) return;
    _pruned = true;
    try {
      final files = dir.listSync().whereType<File>().toList();
      if (files.length <= maxFiles) return;
      files.sort(
        (a, b) => a.statSync().modified.compareTo(b.statSync().modified),
      );
      for (final f in files.take(files.length - maxFiles)) {
        await f.delete();
      }
    } on Object {
      // Best effort.
    }
  }
}

/// A few fixed decode widths, so the same photo in a grid tile and on a
/// detail page shares one decoded copy instead of one per exact size.
int photoDecodeWidth(double logicalWidth, double devicePixelRatio) {
  final px = logicalWidth * devicePixelRatio;
  for (final bucket in const [360, 720, 1080]) {
    if (px <= bucket) return bucket;
  }
  return 1440;
}
