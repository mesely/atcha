import 'dart:async';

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
  await testMain();
}
