import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/helpers/overlap_audit.dart';
import 'devices.dart';

/// The package root (`flutter test` runs there; walk up to be sure).
Directory packageRoot() {
  var dir = Directory.current;
  while (!File('${dir.path}/pubspec.yaml').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) return Directory.current;
    dir = parent;
  }
  return dir;
}

/// Where shots go: `<repo>/screenshots/` (gitignored), or `SCREENS_OUT`.
Directory screenshotsRoot() {
  final custom = screenSetting('SCREENS_OUT', '');
  if (custom.isNotEmpty) return Directory(custom);
  return Directory('${packageRoot().path}/screenshots');
}

/// What the next capture is, set by the harness right before it asks the
/// golden machinery for an image.
class PendingShot {
  PendingShot({
    required this.device,
    required this.clockLabel,
    required this.chrome,
  });

  final ScreenDevice device;

  /// The time painted in the status bar (the frozen clock).
  final String clockLabel;
  final bool chrome;
}

/// A golden comparator that never compares: every `matchesGoldenFile(key)`
/// writes the PNG to `screenshots/<key>`, with the phone's status bar and
/// home indicator painted on top. The screenshot harness installs it in
/// place of the real comparator, so `flutter test screens_test` needs no
/// `--update-goldens` and never fails on pixels.
class ScreenshotWriter extends GoldenFileComparator {
  ScreenshotWriter(this.root);

  final Directory root;

  static PendingShot? pending;

  /// Family used for status-bar text; chosen when fonts load.
  static String? chromeFontFamily;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    await _write(imageBytes, golden);
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) =>
      _write(imageBytes, golden);

  @override
  Uri getTestUri(Uri key, int? version) => key;

  Future<void> _write(Uint8List png, Uri key) async {
    // ATOLYE_AUDIT=1: art painted over text on this screen goes to the log.
    await auditAtGolden(key.toString());
    final shot = pending;
    pending = null;
    var bytes = png;
    if (shot != null && shot.chrome && shot.device.isPhone) {
      bytes = await _withChrome(png, shot);
    }
    final file = File('${root.path}/${key.path}');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }
}

/// Writes the JSON sidecar next to a shot: what it shows and how it went.
void writeShotSidecar(String key, Map<String, Object?> meta) {
  final file = File(
    '${screenshotsRoot().path}/${key.replaceAll('.png', '.json')}',
  );
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(meta));
}

Future<Uint8List> _withChrome(Uint8List png, PendingShot shot) async {
  final codec = await ui.instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final scale = shot.device.outputScale;
  final top = shot.device.safeArea.top * scale;
  final glyph = await _glyphColor(image, top.round());

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImage(image, ui.Offset.zero, ui.Paint());
  canvas.scale(scale);
  final width = image.width / scale;
  final height = image.height / scale;
  switch (shot.device.chrome) {
    case DeviceChrome.ios:
      _paintIos(canvas, width, height, shot, glyph);
    case DeviceChrome.android:
      _paintAndroid(canvas, width, height, shot, glyph);
    case DeviceChrome.none:
      break;
  }
  final out = await recorder.endRecording().toImage(image.width, image.height);
  final data = await out.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  out.dispose();
  return data!.buffer.asUint8List();
}

/// Light glyphs on a dark status-bar area, dark ones on a light area, as
/// the app's own system UI style would pick.
Future<ui.Color> _glyphColor(ui.Image image, int stripHeight) async {
  final data = await image.toByteData();
  if (data == null || stripHeight <= 0) return const ui.Color(0xFF000000);
  final w = image.width;
  var sum = 0.0;
  var n = 0;
  final rows = math.min(stripHeight, image.height);
  for (var y = 0; y < rows; y += 2) {
    for (var x = 0; x < w; x += 4) {
      final i = (y * w + x) * 4;
      final r = data.getUint8(i) / 255;
      final g = data.getUint8(i + 1) / 255;
      final b = data.getUint8(i + 2) / 255;
      sum += 0.2126 * r + 0.7152 * g + 0.0722 * b;
      n++;
    }
  }
  final luminance = n == 0 ? 1.0 : sum / n;
  return luminance > 0.55
      ? const ui.Color(0xFF111111)
      : const ui.Color(0xFFFFFFFF);
}

void _text(
  ui.Canvas canvas,
  String text,
  ui.Offset center,
  double size,
  ui.Color color,
) {
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            fontFamily: ScreenshotWriter.chromeFontFamily,
            fontSize: size,
            fontWeight: ui.FontWeight.w600,
          ),
        )
        ..pushStyle(ui.TextStyle(color: color))
        ..addText(text);
  final paragraph = builder.build()
    ..layout(const ui.ParagraphConstraints(width: 200));
  final w = paragraph.longestLine;
  canvas.drawParagraph(
    paragraph,
    ui.Offset(center.dx - w / 2, center.dy - paragraph.height / 2),
  );
}

void _signal(ui.Canvas canvas, ui.Offset origin, ui.Color color, double h) {
  final paint = ui.Paint()..color = color;
  const bars = 4;
  final barW = h * 0.26;
  final gap = h * 0.14;
  for (var i = 0; i < bars; i++) {
    final bh = h * (0.4 + 0.2 * i);
    final x = origin.dx + i * (barW + gap);
    canvas.drawRRect(
      ui.RRect.fromLTRBR(
        x,
        origin.dy + h - bh,
        x + barW,
        origin.dy + h,
        ui.Radius.circular(barW * 0.3),
      ),
      paint,
    );
  }
}

void _wifi(ui.Canvas canvas, ui.Offset bottom, ui.Color color, double r) {
  final paint = ui.Paint()
    ..color = color
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = r * 0.2
    ..strokeCap = ui.StrokeCap.round;
  for (final f in [1.0, 0.66]) {
    canvas.drawArc(
      ui.Rect.fromCircle(center: bottom, radius: r * f),
      -math.pi * 0.75,
      math.pi * 0.5,
      false,
      paint,
    );
  }
  canvas.drawCircle(
    bottom.translate(0, -r * 0.12),
    r * 0.14,
    ui.Paint()..color = color,
  );
}

void _battery(ui.Canvas canvas, ui.Rect body, ui.Color color) {
  final outline = ui.Paint()
    ..color = color.withValues(alpha: 0.45)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1;
  final radius = ui.Radius.circular(body.height * 0.3);
  canvas.drawRRect(ui.RRect.fromRectAndRadius(body, radius), outline);
  final fill = body.deflate(2);
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(fill.left, fill.top, fill.width * 0.8, fill.height),
      ui.Radius.circular(fill.height * 0.25),
    ),
    ui.Paint()..color = color,
  );
  canvas.drawRRect(
    ui.RRect.fromLTRBR(
      body.right + 1.5,
      body.center.dy - body.height * 0.18,
      body.right + 3,
      body.center.dy + body.height * 0.18,
      const ui.Radius.circular(1),
    ),
    ui.Paint()..color = color.withValues(alpha: 0.45),
  );
}

void _paintIos(
  ui.Canvas canvas,
  double width,
  double height,
  PendingShot shot,
  ui.Color glyph,
) {
  const barCenter = 30.0;
  // Dynamic Island.
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromCenter(
        center: ui.Offset(width / 2, 11 + 37 / 2),
        width: 126,
        height: 37,
      ),
      const ui.Radius.circular(18.5),
    ),
    ui.Paint()..color = const ui.Color(0xFF000000),
  );
  _text(canvas, shot.clockLabel, ui.Offset(width * 0.17, barCenter), 17, glyph);
  final right = width - 24;
  _battery(
    canvas,
    ui.Rect.fromLTWH(right - 26, barCenter - 6.5, 25, 13),
    glyph,
  );
  _wifi(canvas, ui.Offset(right - 41, barCenter + 6), glyph, 9);
  _signal(canvas, ui.Offset(right - 74, barCenter - 6), glyph, 12);
  // Home indicator.
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromCenter(
        center: ui.Offset(width / 2, height - 8 - 2.5),
        width: 134,
        height: 5,
      ),
      const ui.Radius.circular(2.5),
    ),
    ui.Paint()..color = glyph,
  );
}

void _paintAndroid(
  ui.Canvas canvas,
  double width,
  double height,
  PendingShot shot,
  ui.Color glyph,
) {
  final top = shot.device.safeArea.top;
  final barCenter = top / 2;
  _text(canvas, shot.clockLabel, ui.Offset(36, barCenter), 14, glyph);
  if (top >= 28) {
    // Punch-hole camera.
    canvas.drawCircle(
      ui.Offset(width / 2, barCenter),
      top * 0.22,
      ui.Paint()..color = const ui.Color(0xFF000000),
    );
  }
  final right = width - 14;
  _battery(canvas, ui.Rect.fromLTWH(right - 20, barCenter - 5, 18, 10), glyph);
  _signal(canvas, ui.Offset(right - 42, barCenter - 5), glyph, 10);
  _wifi(canvas, ui.Offset(right - 56, barCenter + 5), glyph, 8);
  // Gesture navigation handle.
  final bottom = shot.device.safeArea.bottom;
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromCenter(
        center: ui.Offset(width / 2, height - bottom / 2),
        width: 108,
        height: 4,
      ),
      const ui.Radius.circular(2),
    ),
    ui.Paint()..color = glyph.withValues(alpha: 0.8),
  );
}

/// Installs [ScreenshotWriter] as the golden comparator.
void installScreenshotWriter() {
  goldenFileComparator = ScreenshotWriter(screenshotsRoot());
}

/// Everything decoding uses real async work; this lets the harness decide
/// when images are done (see `ShotContext.settleImages`).
int get pendingImages => PaintingBinding.instance.imageCache.pendingImageCount;
