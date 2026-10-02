import 'dart:convert';
import 'dart:typed_data';

import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/domain/jpeg_metadata.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> _segment(int marker, List<int> payload) => [
  0xFF,
  marker,
  (payload.length + 2) >> 8,
  (payload.length + 2) & 0xFF,
  ...payload,
];

/// A structurally valid JPEG with every kind of metadata a phone writes:
/// EXIF with a GPS block, XMP, an ICC profile, Photoshop IRB, a comment.
Uint8List _jpegWithMetadata() => Uint8List.fromList([
  0xFF, 0xD8, // SOI
  ..._segment(0xE0, [...ascii.encode('JFIF\u0000'), 1, 1, 0, 0, 1, 0, 1, 0, 0]),
  ..._segment(0xE1, [
    ...ascii.encode('Exif\u0000\u0000'),
    ...ascii.encode('GPSLatitude 41.0082 N GPSLongitude 28.9784 E iPhone 15'),
  ]),
  ..._segment(
    0xE1,
    ascii.encode('http://ns.adobe.com/xap/1.0/\u0000<x:xmpmeta/>'),
  ),
  ..._segment(0xE2, [...ascii.encode('ICC_PROFILE\u0000'), 1, 1, 9, 9]),
  ..._segment(0xED, ascii.encode('Photoshop 3.0\u00008BIM')),
  ..._segment(0xFE, ascii.encode('taken at home')),
  ..._segment(0xDB, List.filled(65, 1)), // DQT
  ..._segment(0xC0, [
    8,
    0x04,
    0xB0,
    0x06,
    0x40,
    1,
    1,
    0x11,
    0,
  ]), // SOF0 1600×1200
  ..._segment(0xC4, List.filled(20, 0)), // DHT
  ..._segment(0xDA, [1, 1, 0, 0, 0x3F, 0]), // SOS header
  0x12, 0x34, 0xFF, 0x00, 0x56, // entropy-coded data (with a stuffed FF00)
  0xFF, 0xD9, // EOI
]);

void main() {
  test(
    'strips EXIF (GPS), XMP, IRB and comments; keeps JFIF, ICC and the image',
    () {
      final original = _jpegWithMetadata();
      expect(jpegHasMetadata(original), isTrue);
      final clean = stripJpegMetadata(original)!;
      final text = latin1.decode(clean);
      expect(text, isNot(contains('GPS')));
      expect(text, isNot(contains('Exif')));
      expect(text, isNot(contains('xmpmeta')));
      expect(text, isNot(contains('Photoshop')));
      expect(text, isNot(contains('taken at home')));
      expect(text, isNot(contains('iPhone')));
      expect(text, contains('JFIF'));
      expect(text, contains('ICC_PROFILE'));
      expect(jpegHasMetadata(clean), isFalse);
      // The scan data is copied untouched, ending with EOI.
      expect(clean.sublist(clean.length - 7), [
        0x12,
        0x34,
        0xFF,
        0x00,
        0x56,
        0xFF,
        0xD9,
      ]);
      expect(jpegDimensions(clean), (width: 1600, height: 1200));
    },
  );

  test('the upload pipeline refuses anything that is not a JPEG', () {
    expect(
      stripJpegMetadata(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47])),
      isNull,
    );
    expect(
      () => finishPhoto(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(isA<PhotoProcessingException>()),
    );
    // Truncated segment length.
    expect(
      stripJpegMetadata(
        Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, 0x00, 0x50, 1]),
      ),
      isNull,
    );
  });

  test('finishPhoto returns clean bytes and the real size', () {
    final p = finishPhoto(_jpegWithMetadata());
    expect(jpegHasMetadata(p.bytes), isFalse);
    expect((p.width, p.height), (1600, 1200));
  });
}
