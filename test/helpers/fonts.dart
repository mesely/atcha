import 'package:atcha/design/typography.dart';
import 'package:flutter/services.dart';

/// Lucide is bundled by its package; the 300 weight is the one AtchaIcons uses.
const _lucideFamily = 'packages/lucide_icons_flutter/Lucide300';
const _lucideAsset =
    'packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf';

bool _loaded = false;

/// Registers the real app fonts with the test engine so goldens render
/// Instrument Serif / Instrument Sans and Lucide glyphs instead of Ahem boxes.
Future<void> loadAtchaFonts() async {
  if (_loaded) return;
  final families = <String, List<String>>{
    AtchaType.serifFamily: [
      'assets/fonts/InstrumentSerif-Regular.ttf',
      'assets/fonts/InstrumentSerif-Italic.ttf',
    ],
    AtchaType.sansFamily: [
      'assets/fonts/InstrumentSans-Regular.ttf',
      'assets/fonts/InstrumentSans-Medium.ttf',
      'assets/fonts/InstrumentSans-SemiBold.ttf',
      'assets/fonts/InstrumentSans-Bold.ttf',
    ],
    _lucideFamily: [_lucideAsset],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final asset in entry.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
  _loaded = true;
}
