import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// The library refused access to photos.
class PhotoPermissionDenied implements Exception {
  const PhotoPermissionDenied();
}

/// Picks photos from the library. Returns raw bytes; nothing is uploaded or
/// kept until the memory is saved.
abstract interface class PhotoPicker {
  /// Up to [limit] photos; empty when the person cancels.
  Future<List<Uint8List>> pick({required int limit});
}

class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<List<Uint8List>> pick({required int limit}) async {
    if (limit <= 0) return const [];
    try {
      // requestFullMetadata: false — on iOS the picker then needs no full
      // library permission and hands over the image without its metadata.
      final files = limit == 1
          ? [
              ?await _picker.pickImage(
                source: ImageSource.gallery,
                requestFullMetadata: false,
              ),
            ]
          : await _picker.pickMultiImage(
              limit: limit,
              requestFullMetadata: false,
            );
      return [for (final f in files.take(limit)) await f.readAsBytes()];
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied') || e.code.contains('denied')) {
        throw const PhotoPermissionDenied();
      }
      rethrow;
    }
  }
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => ImagePickerPhotoPicker(),
);
