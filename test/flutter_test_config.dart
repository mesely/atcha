import 'dart:async';
import 'dart:math' as math;

import 'package:atcha/design/art/love.dart';
import 'package:atcha/features/play/presentation/theme_screen.dart';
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
  // The decorations are rolled with a seeded dice, afresh for every test, so
  // a screen shows the same scenes every time.
  loveDice = () => math.Random(11);
  setUp(loveResetRolls);
  // ...and so must the roll of a topic's decks ("Bu sefer: …").
  deckRollSource = () => math.Random(7);
  await testMain();
}
