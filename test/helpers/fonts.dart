import 'package:atcha/design/textures.dart';
import 'package:atcha/design/typography.dart';
import 'package:flutter/services.dart';

/// Phosphor (via forui_phosphor) is bundled by its package; AtchaIcons uses
/// the regular, fill and duotone styles.
const _phosphor = {
  'packages/forui_phosphor/ForuiPhosphorIcons':
      'packages/forui_phosphor/assets/regular.ttf',
  'packages/forui_phosphor/ForuiPhosphorFillIcons':
      'packages/forui_phosphor/assets/fill.ttf',
  'packages/forui_phosphor/ForuiPhosphorDuotoneIcons':
      'packages/forui_phosphor/assets/duotone.ttf',
};

bool _loaded = false;

/// Registers the real app fonts with the test engine so goldens render
/// Inter, Inter Display, Fraunces and Phosphor glyphs instead of Ahem
/// boxes, and decodes the backdrop grain so goldens include it.
Future<void> loadAtchaFonts() async {
  if (_loaded) return;
  final families = <String, List<String>>{
    AtchaType.sansFamily: [
      'assets/fonts/Inter-Regular.ttf',
      'assets/fonts/Inter-Italic.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-SemiBold.ttf',
      'assets/fonts/Inter-Bold.ttf',
    ],
    AtchaType.displayFamily: [
      'assets/fonts/InterDisplay-Medium.ttf',
      'assets/fonts/InterDisplay-SemiBold.ttf',
    ],
    AtchaType.momentFamily: [
      'assets/fonts/Fraunces-Light.ttf',
      'assets/fonts/Fraunces-LightItalic.ttf',
    ],
    AtchaType.momentDisplayFamily: ['assets/fonts/FrauncesDisplay-Light.ttf'],
    // Ukrainian: the Cyrillic fallbacks (Latin glyphs never come from these).
    'InterCyrillic': [
      'assets/fonts/InterCyrillic-Regular.ttf',
      'assets/fonts/InterCyrillic-Medium.ttf',
      'assets/fonts/InterCyrillic-SemiBold.ttf',
      'assets/fonts/InterCyrillic-Bold.ttf',
    ],
    'InterCyrillicDisplay': [
      'assets/fonts/InterCyrillicDisplay-Medium.ttf',
      'assets/fonts/InterCyrillicDisplay-SemiBold.ttf',
    ],
    for (final MapEntry(key: family, value: asset) in _phosphor.entries)
      family: [asset],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final asset in entry.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
  await AtchaTextures.ensureLoaded();
  _loaded = true;
}
