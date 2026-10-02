import 'dart:convert';

import 'package:flutter/services.dart';

import '../../test/helpers/fonts.dart';
import 'output.dart';

/// Loads every font the app bundles (`FontManifest.json`: the app's own
/// families, package fonts such as icon sets, MaterialIcons), so renders
/// follow whatever typography and icons a redesign adds to pubspec.yaml
/// without touching the harness. The shared test helper runs too, for the
/// aliases it registers.
Future<void> loadScreenFonts() async {
  final families = <String>[];
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final family = entry['family']! as String;
    final loader = FontLoader(family);
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
    families.add(family);
  }
  try {
    await loadAtchaFonts();
  } on Object {
    // A stale helper (a font file renamed by a redesign) must not stop
    // the renders; the manifest above already registered everything.
  }
  ScreenshotWriter.chromeFontFamily = _textFamily(families);
}

/// A text family for the painted status bar: a known UI sans when the app
/// bundles one, else its first non-icon family.
String? _textFamily(List<String> families) {
  const preferred = ['Inter', 'InterDisplay', 'InstrumentSans'];
  for (final p in preferred) {
    if (families.contains(p)) return p;
  }
  for (final f in families) {
    final lower = f.toLowerCase();
    if (lower.startsWith('packages/') || lower.contains('icon')) continue;
    return f;
  }
  return null;
}
