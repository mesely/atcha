import 'dart:async';
import 'dart:io';

import 'package:atcha/design/art/love.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixture_http.dart';
import 'support/fonts.dart';
import 'support/output.dart';

/// Runs before every screens_test file: the app's real fonts, a golden
/// comparator that writes PNGs to `screenshots/` instead of comparing, and
/// fixture photos served to `NetworkImage`. See tool/screenshots/README.md.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadScreenFonts();
  installScreenshotWriter();
  loveClock = () => DateTime.utc(2026, 10, 24, 20, 40);
  HttpOverrides.global = FixtureHttpOverrides(
    Directory('${packageRoot().path}/screens_test/fixtures/photos'),
  );
  await testMain();
}
