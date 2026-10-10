import 'dart:async';
import 'dart:math' as math;

import 'package:atcha/app/app.dart';
import 'package:atcha/app/router.dart';
import 'package:atcha/app/theme_choice.dart';
import 'package:atcha/design/tokens.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'devices.dart';
import 'output.dart';
import 'world.dart';

/// Turkish strings, for finding what to tap without hardcoding copy.
final AppLocalizations tr = lookupAppLocalizations(const Locale('tr'));

typedef ShotAction = Future<void> Function(ShotContext s);

String? _surface;

/// Declares the shots of one surface. Output: `screenshots/<name>/`.
void surface(String name, void Function() body) {
  group(name, () {
    final previous = _surface;
    _surface = name;
    try {
      body();
    } finally {
      _surface = previous;
    }
  });
}

/// One state of the real app, rendered on every active device as
/// `screenshots/<surface>/<state>__<device>.png` (+ a `.json` sidecar).
///
/// * [world] builds the in-memory backend for this state.
/// * [at] is the route to open. Tabs (`/today`, `/play`, `/us`) and the
///   signed-out / onboarding / invite routes are opened directly; any other
///   route is pushed over the tab it belongs to ([stack] overrides that,
///   e.g. `['/play', '/play/game/predict', '/play/session/x']`). Null:
///   wherever the app lands for the session.
/// * [act] runs after the screen settled: taps, typing, scrolling.
/// * [fullPage] grows the canvas to the page's scroll height (at most about
///   four screens), to review what is below the fold in one image.
/// * [devices] limits the shot to some device ids.
/// * [note] says what the state shows; it ends up in the sidecar and on the
///   contact sheet.
void shot(
  String state, {
  required ScreenWorld Function() world,
  String? at,
  List<String>? stack,
  ShotAction? act,
  bool fullPage = false,
  Set<String>? devices,
  String? note,
}) {
  final surfaceName = _surface;
  if (surfaceName == null) {
    throw StateError('shot("$state") must be declared inside surface().');
  }
  if (!RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$').hasMatch(state)) {
    throw ArgumentError('State names are snake_case [a-z0-9_]: "$state".');
  }
  final declared = _declared.putIfAbsent(surfaceName, () => []);
  if (declared.contains(state)) {
    throw ArgumentError('"$state" is declared twice in "$surfaceName".');
  }
  declared.add(state);
  final order = declared.length;
  for (final device in activeDevices()) {
    if (devices != null && !devices.contains(device.id)) continue;
    testWidgets('$state · ${device.id}', (tester) async {
      await _render(
        tester,
        surface: surfaceName,
        state: state,
        order: order,
        device: device,
        build: world,
        at: at,
        stack: stack,
        act: act,
        fullPage: fullPage,
        note: note,
      );
    });
  }
}

final _declared = <String, List<String>>{};

/// What an [ShotAction] works with.
class ShotContext {
  ShotContext._(this.tester, this.world, this.device, this._container);

  final WidgetTester tester;
  final ScreenWorld world;
  final ScreenDevice device;
  final ProviderContainer _container;

  /// Turkish strings ([tr]).
  AppLocalizations get t => tr;

  GoRouter get router => _container.read(routerProvider);

  ProviderContainer get container => _container;

  /// Lets frames run until nothing animates (or [max] passes: skeletons
  /// and spinners never stop), then waits for images to decode.
  Future<void> settle({Duration max = const Duration(milliseconds: 2500)}) =>
      _settle(tester, max: max);

  Future<void> pump([Duration duration = Duration.zero]) =>
      tester.pump(duration);

  /// Navigates like `context.go`.
  Future<void> go(String location) async {
    router.go(location);
    await settle();
  }

  /// Navigates like `context.push`.
  Future<void> push(String location) async {
    unawaited(router.push<Object?>(location));
    await settle();
  }

  /// Taps [finder] (scrolled into view first). [settle] false keeps
  /// short-lived things (toasts) on screen: it pumps 400 ms only.
  Future<void> tap(Finder finder, {bool settle = true}) async {
    final target = _one(finder);
    // Preserve a visible control's position. Aligning horizontal rails to
    // their leading edge can move a target beneath an overlay or outside
    // the centered reading column's hit region on wide screens.
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
      await tester.pump();
    }
    expect(target.hitTestable(), findsOneWidget);
    await tester.tap(target);
    if (settle) {
      await this.settle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// Taps the widget showing [text] ([last] when several do, e.g. a
  /// title and its button).
  Future<void> tapText(String text, {bool last = false, bool settle = true}) =>
      tap(last ? find.text(text).last : find.text(text).first, settle: settle);

  /// Taps the control whose semantics label is [label].
  Future<void> tapLabel(String label, {bool settle = true}) =>
      tap(find.bySemanticsLabel(label).first, settle: settle);

  /// Types [text] into [field] (default: the last editable text on
  /// screen, which is the focused sheet or dialog field when one is open).
  Future<void> type(String text, {Finder? field}) async {
    final target = _one(field ?? find.byType(EditableText).last);
    await tester.enterText(target, text);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Hides the keyboard focus (e.g. to show a field's error on blur).
  Future<void> unfocus() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await settle();
  }

  /// Scrolls the page until [finder] is visible.
  /// Scrolls the page until [finder] is visible, building lazy list items
  /// on the way, then puts it near the top ([alignment]).
  Future<void> scrollTo(Finder finder, {double alignment = 0.2}) async {
    if (!_exists(finder)) {
      final main = _mainScrollable();
      if (main != null) {
        await tester.scrollUntilVisible(
          finder,
          300,
          scrollable: main,
          maxScrolls: 100,
        );
      }
    }
    final target = _one(finder);
    await tester.ensureVisible(target);
    await settle();
    await Scrollable.ensureVisible(
      tester.element(target),
      alignment: alignment,
    );
    await settle();
  }

  bool _exists(Finder finder) {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      return false;
    }
  }

  /// The page's own vertical scrollable (the largest one).
  Finder? _mainScrollable() {
    Element? best;
    var bestSize = 0.0;
    for (final element in find.byType(Scrollable).evaluate()) {
      final state = (element as StatefulElement).state;
      if (state is! ScrollableState) continue;
      final position = state.position;
      if (position.axis != Axis.vertical || !position.hasViewportDimension) {
        continue;
      }
      if (position.viewportDimension > bestSize) {
        bestSize = position.viewportDimension;
        best = element;
      }
    }
    final widget = best?.widget;
    return widget == null ? null : find.byWidget(widget);
  }

  Finder _one(Finder finder) {
    if (!_exists(finder)) {
      throw StateError(
        'Nothing on screen matches $finder. The screen changed: update this '
        "shot's act in screens_test/ (find by l10n strings or fixture data).",
      );
    }
    return finder.first;
  }
}

Future<void> _settle(WidgetTester tester, {required Duration max}) async {
  const step = Duration(milliseconds: 100);
  await tester.pump();
  var waited = Duration.zero;
  while (waited < max && tester.binding.hasScheduledFrame) {
    await tester.pump(step);
    waited += step;
  }
  await _settleImages(tester);
}

/// Image decoding is real async work: give it real time, then a frame,
/// until the cache has nothing pending.
Future<void> _settleImages(WidgetTester tester) async {
  for (var i = 0; i < 40 && pendingImages > 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
  // A decoded frame starts the existing artwork fade. Capture its final
  // appearance, not the first frame of the placeholder transition.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

String _baseTab(String location) {
  final path = Uri.parse(location).path;
  if (path.startsWith('/play')) return Routes.play;
  if (path.startsWith('/memories')) return Routes.timeline;
  if (path.startsWith('/discussion')) return Routes.discuss;
  if (path == Routes.importantDates) return Routes.us;
  return Routes.today;
}

bool _opensDirectly(String location) {
  final path = Uri.parse(location).path;
  return const {
        Routes.today,
        Routes.play,
        Routes.discuss,
        Routes.timeline,
        Routes.us,
        Routes.splash,
        Routes.welcome,
        Routes.auth,
        Routes.authCode,
        Routes.onboarding,
      }.contains(path) ||
      path.startsWith('/join/');
}

Future<void> _render(
  WidgetTester tester, {
  required String surface,
  required String state,
  required int order,
  required ScreenDevice device,
  required ScreenWorld Function() build,
  required String? at,
  required List<String>? stack,
  required ShotAction? act,
  required bool fullPage,
  required String? note,
}) async {
  final world = build();
  final key = '$surface/${state}__${device.id}.png';
  final brightness = screenSetting('SCREENS_BRIGHTNESS', 'light') == 'dark'
      ? Brightness.dark
      : Brightness.light;
  final textScale =
      double.tryParse(screenSetting('SCREENS_TEXT_SCALE', '1')) ?? 1;
  final chrome = screenSetting('SCREENS_CHROME', '1') != '0';

  debugDefaultTargetPlatformOverride = device.platform;
  // flutter_test paints shadows as hard slabs by default; shots show the
  // real ones.
  debugDisableShadows = false;
  final view = tester.view;
  final dispatcher = tester.platformDispatcher;
  try {
    _configureView(tester, device, device.size);
    dispatcher
      ..localeTestValue = const Locale('tr', 'TR')
      ..localesTestValue = const [Locale('tr', 'TR')]
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness;

    final overrides = await world.overrides();
    final theme = AtchaThemeVariant.fromKey(screenSetting('SCREENS_THEME', ''));
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...overrides,
          themeChoiceProvider.overrideWith(() => _StartTheme(theme)),
        ],
        // Errors are states to look at, not something to retry into a
        // loading frame.
        retry: (_, _) => null,
        child: const AtchaApp(),
      ),
    );
    // Session → redirect → first screen.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AtchaApp)),
    );
    final context = ShotContext._(tester, world, device, container);
    await context.settle();

    final route = stack ?? _stackFor(at);
    for (final (i, location) in route.indexed) {
      if (i == 0) {
        context.router.go(location);
      } else {
        unawaited(context.router.push<Object?>(location));
      }
      await context.settle();
    }

    Object? actError;
    StackTrace? actStack;
    if (act != null) {
      try {
        await act(context);
      } on Object catch (e, s) {
        actError = e;
        actStack = s;
      }
    }
    await _settleImages(tester);

    var canvas = device.size;
    if (fullPage && actError == null) {
      canvas = await _growToFullPage(tester, device);
    }

    ScreenshotWriter.pending = PendingShot(
      device: device,
      clockLabel: DateFormat('HH:mm').format(world.now),
      // A grown canvas is not a phone screen any more: no status bar.
      chrome: chrome && canvas == device.size,
    );
    await expectLater(find.byType(WidgetsApp).first, matchesGoldenFile(key));

    final location = context.router.state.uri.toString();
    final error = (tester.takeException() as Object?) ?? actError;
    writeShotSidecar(key, {
      'surface': surface,
      'state': state,
      'order': order,
      'device': device.id,
      'deviceLabel': device.label,
      'logicalSize': [canvas.width, canvas.height],
      'outputScale': device.outputScale,
      'route': location,
      'fullPage': fullPage,
      'note': ?note,
      'brightness': brightness.name,
      'textScale': textScale,
      'problem': ?(error == null ? null : _describe(error)),
    });

    // Let toasts and other timed things finish before the tree goes.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    if (error != null) {
      if (actStack != null) {
        Error.throwWithStackTrace(error, actStack);
      }
      throw error;
    }
  } finally {
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
    view.reset();
    dispatcher.clearAllTestValues();
  }
}

List<String> _stackFor(String? at) {
  if (at == null) return const [];
  if (_opensDirectly(at)) return [at];
  return [_baseTab(at), at];
}

void _configureView(WidgetTester tester, ScreenDevice device, Size size) {
  final view = tester.view;
  final scale = device.outputScale;
  view
    ..physicalSize = size * scale
    ..devicePixelRatio = scale
    ..padding = FakeViewPadding(
      top: device.safeArea.top * scale,
      bottom: device.safeArea.bottom * scale,
    )
    ..viewPadding = FakeViewPadding(
      top: device.safeArea.top * scale,
      bottom: device.safeArea.bottom * scale,
    );
}

/// Full-page shots stop at about four phone screens: long feeds (Biz, all
/// date ideas) would otherwise become images too tall to review.
const double _fullPageMax = 3600;

/// Grows the canvas until the tallest vertical scrollable fits entirely
/// (up to [_fullPageMax]).
Future<Size> _growToFullPage(WidgetTester tester, ScreenDevice device) async {
  var size = device.size;
  for (var i = 0; i < 4; i++) {
    double extra = 0;
    for (final element in find.byType(Scrollable).evaluate()) {
      final state = (element as StatefulElement).state;
      if (state is! ScrollableState) continue;
      final position = state.position;
      if (position.axis != Axis.vertical || !position.hasContentDimensions) {
        continue;
      }
      if (position.viewportDimension < size.height * 0.5) continue;
      extra = math.max(extra, position.maxScrollExtent);
    }
    if (extra < 1) break;
    size = Size(size.width, math.min(size.height + extra, _fullPageMax));
    _configureView(tester, device, size);
    await _settle(tester, max: const Duration(milliseconds: 800));
  }
  return size;
}

String _describe(Object error) {
  final text = error is FlutterError ? error.toStringDeep() : '$error';
  final lines = text.split('\n').where((l) => l.trim().isNotEmpty).take(8);
  return lines.join('\n');
}

/// Starts the app in the theme `SCREENS_THEME` names (red by default);
/// choosing another in Settings still works.
class _StartTheme extends ThemeChoiceController {
  _StartTheme(this.initial);

  final AtchaThemeVariant initial;

  @override
  AtchaThemeVariant build() => initial;
}
