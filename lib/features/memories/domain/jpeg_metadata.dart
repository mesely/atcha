import 'dart:typed_data';

/// Removes metadata segments from a JPEG and keeps the image itself.
///
/// Dropped: APP1 (EXIF, including GPS location, and XMP), APP3–APP15
/// (maker notes, Photoshop IRB, IPTC…) and COM comments. Kept: APP0 (JFIF),
/// APP2 only when it is an ICC colour profile (colour, no personal data),
/// and every segment the decoder needs. Everything from the start of scan
/// on is copied verbatim.
///
/// The photo pipeline re-encodes before calling this, with the EXIF
/// orientation applied to the pixels, so dropping the orientation tag never
/// rotates a photo. Returns null when [bytes] is not a well-formed JPEG.
Uint8List? stripJpegMetadata(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  final out = BytesBuilder(copy: false)..add(const [0xFF, 0xD8]);
  var i = 2;
  while (i < bytes.length) {
    if (bytes[i] != 0xFF) return null;
    // Fill bytes (0xFF padding) may precede a marker.
    while (i < bytes.length && bytes[i] == 0xFF) {
      i++;
    }
    if (i >= bytes.length) return null;
    final marker = bytes[i];
    i++;
    if (marker == 0xD9) {
      out.add(const [0xFF, 0xD9]);
      return out.toBytes();
    }
    // Standalone markers carry no length.
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
      out.add([0xFF, marker]);
      continue;
    }
    if (i + 2 > bytes.length) return null;
    final length = (bytes[i] << 8) | bytes[i + 1];
    if (length < 2 || i + length > bytes.length) return null;
    final segment = Uint8List.sublistView(bytes, i, i + length);
    if (marker == 0xDA) {
      // Start of scan: the rest is image data up to (and including) EOI.
      out
        ..add([0xFF, marker])
        ..add(Uint8List.sublistView(bytes, i));
      return out.toBytes();
    }
    if (_keep(marker, segment)) {
      out
        ..add([0xFF, marker])
        ..add(segment);
    }
    i += length;
  }
  return null;
}

bool _keep(int marker, Uint8List segment) {
  if (marker == 0xFE) return false; // COM
  if (marker == 0xE0) return true; // APP0 / JFIF
  if (marker == 0xE2) return _startsWith(segment, 2, 'ICC_PROFILE\u0000');
  if (marker >= 0xE1 && marker <= 0xEF) return false; // APP1, APP3–APP15
  return true;
}

bool _startsWith(Uint8List data, int offset, String ascii) {
  if (data.length < offset + ascii.length) return false;
  for (var k = 0; k < ascii.length; k++) {
    if (data[offset + k] != ascii.codeUnitAt(k)) return false;
  }
  return true;
}

/// Whether [bytes] still carries an EXIF / XMP block or comments; used to
/// verify the pipeline (tests) and refuse anything that slipped through.
bool jpegHasMetadata(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return false;
  var i = 2;
  while (i + 4 <= bytes.length) {
    if (bytes[i] != 0xFF) return false;
    final marker = bytes[i + 1];
    if (marker == 0xDA || marker == 0xD9) return false;
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
      i += 2;
      continue;
    }
    final length = (bytes[i + 2] << 8) | bytes[i + 3];
    final segment = Uint8List.sublistView(
      bytes,
      i + 2,
      (i + 2 + length).clamp(0, bytes.length),
    );
    if (!_keep(marker, segment)) return true;
    i += 2 + length;
  }
  return false;
}

/// Pixel size from the JPEG frame header, or null.
({int width, int height})? jpegDimensions(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  var i = 2;
  while (i + 9 <= bytes.length) {
    if (bytes[i] != 0xFF) return null;
    final marker = bytes[i + 1];
    if (marker == 0xD9 || marker == 0xDA) return null;
    final length = (bytes[i + 2] << 8) | bytes[i + 3];
    final isFrame =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isFrame) {
      final height = (bytes[i + 5] << 8) | bytes[i + 6];
      final width = (bytes[i + 7] << 8) | bytes[i + 8];
      return (width: width, height: height);
    }
    i += 2 + length;
  }
  return null;
}
