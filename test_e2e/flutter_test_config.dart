import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../test/helpers/fonts.dart';
import 'support/driver.dart';

/// Real fonts for the screenshots, and real sockets for the backend.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAtchaFonts();
  allowRealNetwork();
  await testMain();
}
