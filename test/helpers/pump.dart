import 'package:atcha/design/theme.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'golden.dart';

/// Logical screen presets with realistic safe areas.
class AtchaDevice {
  const AtchaDevice({
    required this.name,
    required this.size,
    required this.padding,
    this.pixelRatio = 2,
  });

  /// Compact Android phone, gesture navigation.
  static const small = AtchaDevice(
    name: 'small',
    size: Size(360, 690),
    padding: EdgeInsets.only(top: 24, bottom: 16),
  );

  /// iPhone 15 / 16 class: Dynamic Island + home indicator.
  static const standard = AtchaDevice(
    name: 'standard',
    size: Size(393, 852),
    padding: EdgeInsets.only(top: 59, bottom: 34),
  );

  /// Pro Max class.
  static const large = AtchaDevice(
    name: 'large',
    size: Size(430, 932),
    padding: EdgeInsets.only(top: 59, bottom: 34),
  );

  final String name;
  final Size size;
  final EdgeInsets padding;

  /// Kept at 2× so goldens stay readable and small; layout is in logical px.
  final double pixelRatio;

  /// Same device with a taller canvas, for long gallery pages.
  AtchaDevice withHeight(double height, {String? name}) => AtchaDevice(
    name: name ?? this.name,
    size: Size(size.width, height),
    padding: padding,
    pixelRatio: pixelRatio,
  );
}

/// Pumps [child] inside the real app shell (theme, localizations) on
/// [device], with text scale, brightness, locale and reduced motion
/// applied through the test platform dispatcher, exactly as a phone would
/// report them.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('tr'),
  bool reduceMotion = false,
  Duration pumpFor = const Duration(seconds: 1),
  bool forGolden = false,
  bool captureBoundary = false,
  List<Override>? overrides,
  AtchaThemeVariant variant = AtchaThemeVariant.red,
}) async {
  // flutter_test paints shadows as hard slabs; goldens show the real ones.
  // expectScreenGolden restores the flag before the test ends.
  if (forGolden) debugDisableShadows = false;
  final view = tester.view;
  view.physicalSize = device.size * device.pixelRatio;
  view.devicePixelRatio = device.pixelRatio;
  view.padding = FakeViewPadding(
    top: device.padding.top * device.pixelRatio,
    bottom: device.padding.bottom * device.pixelRatio,
  );
  view.viewPadding = view.padding;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduceMotion);
  addTearDown(view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final app = MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAtchaTheme(variant),
    darkTheme: buildAtchaTheme(variant),
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
  final scopedApp = overrides == null
      ? app
      : ProviderScope(overrides: overrides, child: app);
  await tester.pumpWidget(
    captureBoundary
        ? RepaintBoundary(
            key: const ValueKey('screen-capture'),
            child: scopedApp,
          )
        : scopedApp,
  );
  // A fixed pump, not pumpAndSettle: skeletons and spinners never settle.
  await tester.pump();
  await tester.pump(pumpFor);
  // Art objects and photos decode asynchronously; a golden must not race
  // them (it would differ between a full-suite run and an isolated one).
  if (forGolden) await settleImages(tester);
}
