import 'dart:io';

import 'package:flutter/widgets.dart';

/// A screen the harness renders on. Layout uses [size] (logical pixels)
/// and [safeArea]; the PNG is written at [outputScale], whatever the real
/// device's [nominalPixelRatio] is (an iPhone 15 is @3x; @2x keeps files
/// reasonable and changes nothing about layout).
@immutable
class ScreenDevice {
  const ScreenDevice({
    required this.id,
    required this.label,
    required this.size,
    required this.nominalPixelRatio,
    required this.outputScale,
    required this.platform,
    this.safeArea = EdgeInsets.zero,
    this.chrome = DeviceChrome.none,
  });

  /// iPhone 15 / 16: 393×852 @3x, Dynamic Island and home indicator.
  static const iphone15 = ScreenDevice(
    id: 'iphone15',
    label: 'iPhone 15',
    size: Size(393, 852),
    nominalPixelRatio: 3,
    outputScale: 2,
    platform: TargetPlatform.iOS,
    safeArea: EdgeInsets.only(top: 59, bottom: 34),
    chrome: DeviceChrome.ios,
  );

  /// Pixel 8: 412×915 @2.625, punch-hole status bar, gesture navigation.
  static const pixel8 = ScreenDevice(
    id: 'pixel8',
    label: 'Pixel 8',
    size: Size(412, 915),
    nominalPixelRatio: 2.625,
    outputScale: 2,
    platform: TargetPlatform.android,
    safeArea: EdgeInsets.only(top: 32, bottom: 24),
    chrome: DeviceChrome.android,
  );

  /// A compact Android phone: 360×780 @2x, gesture navigation.
  static const androidSmall = ScreenDevice(
    id: 'android_small',
    label: 'Android 360',
    size: Size(360, 780),
    nominalPixelRatio: 2,
    outputScale: 2,
    platform: TargetPlatform.android,
    safeArea: EdgeInsets.only(top: 24, bottom: 16),
    chrome: DeviceChrome.android,
  );

  /// A narrow browser window (or a phone-sized web view): 600×960 @1x.
  static const webNarrow = ScreenDevice(
    id: 'web_narrow',
    label: 'Web 600',
    size: Size(600, 960),
    nominalPixelRatio: 1,
    outputScale: 1,
    platform: TargetPlatform.macOS,
  );

  /// A desktop browser: 1440×900 @1x.
  static const webDesktop = ScreenDevice(
    id: 'web_desktop',
    label: 'Web 1440',
    size: Size(1440, 900),
    nominalPixelRatio: 1,
    outputScale: 1,
    platform: TargetPlatform.macOS,
  );

  static const all = [iphone15, pixel8, androidSmall, webNarrow, webDesktop];

  /// The default set: one iPhone, one small Android.
  static const phone = [iphone15, androidSmall];

  final String id;
  final String label;
  final Size size;
  final double nominalPixelRatio;
  final double outputScale;
  final TargetPlatform platform;
  final EdgeInsets safeArea;
  final DeviceChrome chrome;

  bool get isPhone => chrome != DeviceChrome.none;
}

/// The system UI painted over a phone shot (status bar, home indicator):
/// purely cosmetic, drawn on the PNG after capture, so layout is untouched.
enum DeviceChrome { none, ios, android }

/// Which devices this run renders.
///
/// `SCREENS_DEVICES` (environment or `--dart-define`):
///   `phone` (default) iPhone 15 + small Android
///   `full`            all five devices
///   a comma list      device ids, e.g. `iphone15,web_desktop`
List<ScreenDevice> activeDevices() {
  const defined = String.fromEnvironment('SCREENS_DEVICES');
  final raw = defined.isNotEmpty
      ? defined
      : (Platform.environment['SCREENS_DEVICES'] ?? 'phone');
  final value = raw.trim().toLowerCase();
  if (value.isEmpty || value == 'phone') return ScreenDevice.phone;
  if (value == 'full' || value == 'all') return ScreenDevice.all;
  final ids = value.split(',').map((s) => s.trim()).toSet();
  final picked = [
    for (final d in ScreenDevice.all)
      if (ids.contains(d.id)) d,
  ];
  if (picked.isEmpty) {
    throw ArgumentError(
      'SCREENS_DEVICES="$raw" names no device. Use phone, full, or ids from '
      '${ScreenDevice.all.map((d) => d.id).join(', ')}.',
    );
  }
  return picked;
}

/// A setting read from the environment or a `--dart-define`.
String screenSetting(String name, String fallback) {
  final defined = switch (name) {
    'SCREENS_THEME' => const String.fromEnvironment('SCREENS_THEME'),
    'SCREENS_BRIGHTNESS' => const String.fromEnvironment('SCREENS_BRIGHTNESS'),
    'SCREENS_TEXT_SCALE' => const String.fromEnvironment('SCREENS_TEXT_SCALE'),
    'SCREENS_CHROME' => const String.fromEnvironment('SCREENS_CHROME'),
    'SCREENS_OUT' => const String.fromEnvironment('SCREENS_OUT'),
    _ => '',
  };
  if (defined.isNotEmpty) return defined;
  return Platform.environment[name] ?? fallback;
}
