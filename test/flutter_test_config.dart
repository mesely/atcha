import 'dart:async';

import 'package:atcha/design/art/love.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fonts.dart';
import 'helpers/golden.dart';

/// Runs before every test file: real fonts everywhere, and a golden
/// comparator that tolerates sub-pixel antialiasing differences between
/// machines.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAtchaFonts();
  installTolerantGoldenComparator();
  // The pair's scene follows the 8-hour block; goldens must not.
  loveClock = () => DateTime.utc(2026, 10, 24, 20, 40);
  await testMain();
}
