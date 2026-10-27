import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes what is on screen to `$ATOLYE_SHOTS/<name>.png` (2x), when the
/// `ATOLYE_SHOTS` environment variable names a folder; does nothing
/// otherwise. For comparing a screen with its frame of the Atölye board:
///
///     ATOLYE_SHOTS=/tmp/atolye_shots flutter test <file>
///     python3 tool/v111/compare_board.py bugun-invite
///
/// Call it after the screen has settled (and `settleImages`).
Future<void> boardShot(WidgetTester tester, String name) async {
  final dir = Platform.environment['ATOLYE_SHOTS'];
  if (dir == null || dir.isEmpty) return;
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(dir).createSync(recursive: true);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
