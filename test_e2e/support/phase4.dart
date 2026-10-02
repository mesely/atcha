// Helpers for the Phase 4 journeys: game rounds driven through the UI and
// the API, photos that carry location metadata, captured exports.
import 'dart:convert';
import 'dart:typed_data';

import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/settings/data/export_sharer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver.dart';
import 'stack.dart';

List<int> _segment(int marker, List<int> payload) => [
  0xFF,
  marker,
  (payload.length + 2) >> 8,
  (payload.length + 2) & 0xFF,
  ...payload,
];

/// A JPEG as a phone writes it: EXIF with GPS coordinates and the device
/// model, XMP, a comment, then the frame.
Uint8List jpegWithLocation() => Uint8List.fromList([
  0xFF, 0xD8,
  ..._segment(0xE0, [...ascii.encode('JFIF\u0000'), 1, 1, 0, 0, 1, 0, 1, 0, 0]),
  ..._segment(0xE1, [
    ...ascii.encode('Exif\u0000\u0000'),
    ...ascii.encode('GPSLatitude 41.0369 GPSLongitude 28.9850 Pixel 9'),
  ]),
  ..._segment(
    0xE1,
    ascii.encode('http://ns.adobe.com/xap/1.0/\u0000<x:xmpmeta/>'),
  ),
  ..._segment(0xFE, ascii.encode('Moda sahili')),
  ..._segment(0xDB, List.filled(65, 1)),
  ..._segment(0xC0, [8, 0x03, 0x00, 0x04, 0x00, 1, 1, 0x11, 0]), // 1024×768
  ..._segment(0xC4, List.filled(20, 0)),
  ..._segment(0xDA, [1, 1, 0, 0, 0x3F, 0]),
  0x12, 0x34, 0x56, 0x78,
  0xFF, 0xD9,
]);

/// The library hands over [photos] (the test host has no picker).
class E2ePhotoPicker implements PhotoPicker {
  E2ePhotoPicker(this.photos);

  final List<Uint8List> photos;

  @override
  Future<List<Uint8List>> pick({required int limit}) async =>
      photos.take(limit).toList();
}

/// The platform-independent part of the real pipeline (metadata stripping,
/// size, limits). The native re-encoder doesn't exist on the test host.
class StripOnlyPhotoProcessor implements PhotoProcessor {
  const StripOnlyPhotoProcessor();

  @override
  Future<ProcessedPhoto> process(Uint8List original) async =>
      finishPhoto(original);
}

class CapturingExportSharer implements ExportSharer {
  final files = <(String, String)>[];

  @override
  Future<void> shareJson(String fileName, String json, {Rect? origin}) async =>
      files.add((fileName, json));
}

/// Items of a round as the server reports them to [client]'s user.
Future<List<Map<String, Object?>>> roundItems(Driver d, String activityId) =>
    d.api(() async {
      final s = await d.client.rpc<Object?>(
        'get_session',
        params: {'p_activity': activityId},
      );
      return [
        for (final i in ((s! as Map)['items'] as List))
          (i as Map).cast<String, Object?>(),
      ];
    });

/// A valid value for [item]'s format; [variant] picks a different option.
Map<String, Object?> valueFor(
  Map<String, Object?> item, {
  int variant = 0,
  String text = 'Bir akşam yürüyüşü',
}) {
  final options = (item['options'] as List?) ?? const [];
  return switch (item['format']) {
    'text' => {'text': text},
    'choice' ||
    'binary' => {'choice': (options[variant % options.length] as Map)['id']},
    'scale' => {'scale': 1 + variant % 5},
    'who' => {'who': variant.isEven ? 'me' : 'partner'},
    _ => throw StateError('unknown format ${item['format']}'),
  };
}

/// The partner plays every item of a round, with guesses where the game
/// asks for them.
Future<void> partnerPlaysRound(
  Driver d,
  Partner p,
  List<Map<String, Object?>> items,
) => d.api(() async {
  for (final (i, item) in items.indexed) {
    await p.rpc('submit_answer', {
      'p_item': item['id'],
      'p_value': valueFor(item, variant: i + 1, text: 'Ece cevabı $i'),
      'p_prediction': item['allow_prediction'] == true
          ? valueFor(item, variant: i, text: 'Ece tahmini $i')
          : null,
      'p_client_id': uuid(),
    });
  }
});

/// Fills one composer step the way a person would.
Future<void> _fill(
  Driver d,
  Map<String, Object?> item,
  String text, {
  required int option,
}) async {
  switch (item['format']) {
    case 'text':
      await d.type(
        text,
        index: d.tester.widgetList(find.byType(EditableText)).length - 1,
      );
    case 'choice' || 'binary':
      final options = item['options']! as List;
      final label =
          ((options[option % options.length] as Map)['label']! as Map)['tr']!
              as String;
      await d.tapText(label);
    case 'scale':
      await d.tap(find.bySemanticsLabel(RegExp('^${1 + option % 5}')));
    case 'who':
      await d.tapText('Ben');
  }
  await d.settle(rounds: 2);
}

/// Answers item [index] of a round in the UI: your answer, then (in
/// prediction games) your guess, then "Gönder".
Future<void> answerRoundItemInUi(
  Driver d,
  Map<String, Object?> item, {
  required int index,
  required int total,
}) async {
  await d.untilText('${index + 1}/$total');
  await d.settle(rounds: 8);
  await _fill(d, item, 'Deniz cevabı $index', option: index);
  if (item['mode'] == 'predict') {
    await d.tapText('Devam');
    await d.untilShows('ne dedi?');
    await d.settle(rounds: 8);
    await _fill(d, item, 'Deniz tahmini $index', option: index + 1);
  }
  await d.tapText('Gönder');
  await d.settle(rounds: 4);
}
