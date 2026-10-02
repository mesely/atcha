import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/jpeg_metadata.dart';

/// A photo ready to upload: a re-encoded JPEG with no metadata.
@immutable
class ProcessedPhoto {
  const ProcessedPhoto({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

/// Why a picked photo can't be used.
enum PhotoProblem { unreadable, tooLarge }

class PhotoProcessingException implements Exception {
  const PhotoProcessingException(this.problem);

  final PhotoProblem problem;
}

/// Turns a picked image into an upload: downscaled, re-encoded as JPEG,
/// orientation applied to the pixels, and every metadata block (EXIF with
/// GPS location, XMP, comments) removed before it leaves the device.
abstract interface class PhotoProcessor {
  Future<ProcessedPhoto> process(Uint8List original);
}

/// Bucket limit is 8 MB; a re-encoded photo is far below it, so anything
/// larger means the encoder failed to shrink it.
const maxUploadBytes = 8 * 1024 * 1024;

/// Longest side kept for a memory photo.
const photoTargetSide = 2048;

class CompressingPhotoProcessor implements PhotoProcessor {
  const CompressingPhotoProcessor();

  @override
  Future<ProcessedPhoto> process(Uint8List original) async {
    Uint8List encoded;
    try {
      encoded = await FlutterImageCompress.compressWithList(
        original,
        minWidth: photoTargetSide,
        minHeight: photoTargetSide,
        quality: 82,
        // Defaults relied on: JPEG output, the EXIF orientation applied to
        // the pixels (autoCorrectionAngle), and EXIF dropped (keepExif).
      );
    } on Object {
      throw const PhotoProcessingException(PhotoProblem.unreadable);
    }
    return finishPhoto(encoded);
  }
}

/// The platform-independent tail of the pipeline: strip whatever metadata
/// the encoder kept, read the size, enforce the upload limit.
ProcessedPhoto finishPhoto(Uint8List jpeg) {
  final clean = stripJpegMetadata(jpeg);
  if (clean == null || jpegHasMetadata(clean)) {
    throw const PhotoProcessingException(PhotoProblem.unreadable);
  }
  if (clean.length > maxUploadBytes) {
    throw const PhotoProcessingException(PhotoProblem.tooLarge);
  }
  final size = jpegDimensions(clean);
  if (size == null) {
    throw const PhotoProcessingException(PhotoProblem.unreadable);
  }
  return ProcessedPhoto(bytes: clean, width: size.width, height: size.height);
}

final photoProcessorProvider = Provider<PhotoProcessor>(
  (ref) => const CompressingPhotoProcessor(),
);
