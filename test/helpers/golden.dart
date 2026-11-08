import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'overlap_audit.dart';
import 'pump.dart';

/// Allowed share of differing pixels before a golden fails. Font
/// rasterization differs slightly between hosts; layout regressions don't.
const double goldenTolerance = 0.005;

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    await auditAtGolden(golden.pathSegments.last);
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= goldenTolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {
    await auditAtGolden(golden.pathSegments.last);
    return super.update(golden, imageBytes);
  }
}

/// Goldens are rendered on macOS (the reference fonts and rasterizer). On
/// other hosts (Linux CI) `ATCHA_GOLDENS=skip` keeps every test running —
/// pumps, finders, interactions — and skips only the pixel comparison.
class _SkippingComparator extends GoldenFileComparator {
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    await auditAtGolden(golden.pathSegments.last);
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {}
}

void installTolerantGoldenComparator() {
  if (Platform.environment['ATCHA_GOLDENS'] == 'skip') {
    goldenFileComparator = _SkippingComparator();
    return;
  }
  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = _TolerantComparator(
      Uri.parse('${current.basedir}test.dart'),
    );
  }
}

/// A `testWidgets` whose body may turn shadows on (`pumpScreen(forGolden:
/// true)`). The flag is put back right after the body: the framework checks
/// that a test left painting alone before any tear-down runs.
void testGolden(
  String description,
  Future<void> Function(WidgetTester tester) body, {
  Object? tags,
}) {
  testWidgets(description, (tester) async {
    try {
      await body(tester);
    } finally {
      debugDisableShadows = true;
    }
  }, tags: tags);
}

/// Compares the whole screen with `test/goldens/<name>_<device>.png`.
///
/// Call from a test file that lives one directory below `test/`.
Future<void> expectScreenGolden(String name, AtchaDevice device) async {
  try {
    await expectLater(
      find.byType(WidgetsApp).first,
      matchesGoldenFile('../goldens/${name}_${device.name}.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

/// Decodes every image on screen (3D art objects, photos) and repaints, so
/// a golden never races asset decoding: in a long suite an image may already
/// be cached, alone it may not, and the capture would differ.
Future<void> settleImages(
  WidgetTester tester, {
  bool finishArtFade = false,
}) async {
  final elements = find.byType(Image).evaluate().toList();
  await tester.runAsync(() async {
    // A stored photo the fakes cannot sign fails like it would offline and
    // shows its placeholder; that is the picture, not an error here.
    await Future.wait([
      for (final element in elements)
        precacheImage(
          (element.widget as Image).image,
          element,
          onError: (_, _) {},
        ),
    ]).timeout(const Duration(seconds: 3), onTimeout: () => const []);
  });
  await tester.pump();
  await tester.pump();
  // Final-frame captures can finish the decoded artwork's existing 120 ms
  // transition. Mid-animation goldens keep their explicitly chosen clock.
  if (finishArtFade) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}
