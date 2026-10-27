// Drives the real AtchaApp in a widget test against the real backend.
//
// The widget tester runs on a fake clock; network I/O runs on the real one.
// [Driver.until] alternates the two: a slice of real time (sockets deliver,
// isolates answer) and a frame on the fake clock (microtasks, timers,
// animations), until the UI shows what the step expects.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/app/app.dart';
import 'package:atcha/core/offline/connectivity.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/supabase_providers.dart';
import 'package:atcha/features/premium/data/store_gateway.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../test/fakes/fake_account.dart';
import 'stack.dart';

/// iPhone 15 class: 393 × 852 with Dynamic Island and home indicator.
const _size = Size(393, 852);
const _ratio = 2.0;
const _top = 59.0;
const _bottom = 34.0;

/// Where screenshots land.
const screensDir = 'test_e2e/screens';

class Driver {
  Driver(this.tester, this.env);

  final WidgetTester tester;
  final StackEnv env;
  late SharedPreferences prefs;
  late SupabaseClient client;
  final network = SwitchableNetwork();
  SemanticsHandle? _semantics;

  /// What the app's connectivity provider reports (the OS signal).
  final connectivity = StreamController<bool>.broadcast();
  bool _deviceOnline = true;

  /// Sets up the phone: Turkish locale, device size, real shadows for
  /// screenshots, real networking, empty storage.
  Future<void> boot({Map<String, Object> prefs = const {}}) async {
    final view = tester.view;
    view.physicalSize = _size * _ratio;
    view.devicePixelRatio = _ratio;
    view.padding = const FakeViewPadding(
      top: _top * _ratio,
      bottom: _bottom * _ratio,
    );
    view.viewPadding = view.padding;
    tester.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
    tester.platformDispatcher.localeTestValue = const Locale('tr', 'TR');
    addTearDown(view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    debugDisableShadows = false;
    _semantics = tester.ensureSemantics();

    // test_e2e/ is a test directory the analyzer doesn't recognise as one.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(prefs);
    this.prefs = await SharedPreferences.getInstance();
    client = (await tester.runAsync(() async => appClient(env, network)))!;
  }

  /// Pumps the real app (router, redirects, every repository) wired to
  /// [client]. Call again with a new client to simulate a restart.
  Future<void> launch({
    List<Override> extra = const [],
    StoreGateway? store,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          supabaseClientProvider.overrideWithValue(client),
          // Widget tests have real HTTP but no native billing channel.
          // Purchase scenarios inject transactions explicitly and still use
          // the real server verifier; other flows expose an unavailable store.
          storeGatewayProvider.overrideWithValue(
            store ?? FakeStoreGateway(available: false),
          ),
          connectivityProvider.overrideWith((ref) async* {
            yield _deviceOnline;
            yield* connectivity.stream;
          }),
          ...extra,
        ],
        child: const AtchaApp(),
      ),
    );
    await settle();
  }

  /// Kills the app: the widget tree (and every provider, timer and
  /// listener) goes away. Storage ([prefs]) survives, as on a phone.
  Future<void> kill() async {
    await tester.pumpWidget(const SizedBox());
    await settle();
  }

  /// Kills the app and starts it again, the way a phone does: storage
  /// survives, the auth session is recovered from what supabase_flutter
  /// would have persisted, and the device's connectivity is whatever
  /// [online] says.
  Future<void> relaunch({bool online = true}) async {
    final session = client.auth.currentSession;
    final persisted = session == null ? null : jsonEncode(session.toJson());
    await kill();
    final old = client;
    network.online = online;
    _deviceOnline = online;
    client = (await tester.runAsync(() async {
      final next = appClient(env, network);
      if (persisted != null) await next.auth.recoverSession(persisted);
      return next;
    }))!;
    await disposeClient(tester, old);
    await launch();
  }

  /// Takes the device off the network (requests are refused) and tells the
  /// app the OS lost connectivity.
  Future<void> goOffline({bool tellApp = true}) async {
    network.online = false;
    if (tellApp) {
      _deviceOnline = false;
      connectivity.add(false);
    }
    await settle();
  }

  Future<void> goOnline({bool tellApp = true}) async {
    network.online = true;
    if (tellApp) {
      _deviceOnline = true;
      connectivity.add(true);
    }
    await settle();
  }

  /// Sends the app to the background and brings it back, through every
  /// lifecycle state a phone reports on the way.
  Future<void> backgroundAndResume() async {
    final binding = tester.binding;
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await settle(rounds: 2);
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await settle();
  }

  /// A short slice of real time plus a few frames.
  Future<void> settle({int rounds = 6}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Pumps until [condition] holds, giving the network real time between
  /// frames. Fails with [reason] and a dump of the visible texts.
  Future<void> until(
    bool Function() condition, {
    required String reason,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final watch = Stopwatch()..start();
    while (!condition()) {
      if (watch.elapsed > timeout) {
        fail(
          'Timed out after ${timeout.inSeconds}s waiting for: $reason\n'
          'Location: ${location()}\n'
          'Visible text:\n  ${visibleTexts().join('\n  ')}',
        );
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pump(const Duration(milliseconds: 60));
  }

  Future<void> untilFound(
    Finder finder, {
    Duration timeout = const Duration(seconds: 25),
  }) => until(
    () => finder.evaluate().isNotEmpty,
    reason: finder.describeMatch(Plurality.one),
    timeout: timeout,
  );

  Future<void> untilText(
    String text, {
    Duration timeout = const Duration(seconds: 25),
  }) => untilFound(find.text(text, findRichText: true), timeout: timeout);

  /// Polls the backend (outside the fake clock) until [check] holds,
  /// pumping frames in between so the app keeps running.
  Future<void> untilServer(
    Future<bool> Function() check, {
    required String reason,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final watch = Stopwatch()..start();
    while (!(await tester.runAsync(check) ?? false)) {
      if (watch.elapsed > timeout) {
        fail(
          'Timed out after ${timeout.inSeconds}s waiting for the server: '
          '$reason',
        );
      }
      await tester.pump(const Duration(milliseconds: 60));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
    }
  }

  /// Waits until some text on screen contains [needle].
  Future<void> untilShows(
    String needle, {
    Duration timeout = const Duration(seconds: 25),
  }) => until(
    () => showsText(needle),
    reason: 'text containing "$needle"',
    timeout: timeout,
  );

  Future<void> untilLocation(
    String path, {
    Duration timeout = const Duration(seconds: 25),
  }) =>
      until(() => location() == path, reason: 'route $path', timeout: timeout);

  /// Runs real async work (API calls of the partner, admin assertions)
  /// outside the fake clock.
  Future<T> api<T>(Future<T> Function() run) async {
    final result = await tester.runAsync(run);
    return result as T;
  }

  /// The router's current location (path only).
  String? location() {
    final nav = find.byType(Navigator);
    if (nav.evaluate().isEmpty) return null;
    try {
      return GoRouter.of(tester.element(nav.first)).state.uri.path;
    } on Object {
      return null;
    }
  }

  GoRouter get router =>
      GoRouter.of(tester.element(find.byType(Navigator).first));

  /// Every Text / RichText string on screen, for diagnostics and leak
  /// checks.
  List<String> visibleTexts() {
    final out = <String>[];
    for (final e in find.byType(RichText).evaluate()) {
      final w = e.widget as RichText;
      final s = w.text.toPlainText().trim();
      if (s.isNotEmpty) out.add(s);
    }
    for (final e in find.byType(EditableText).evaluate()) {
      final s = (e.widget as EditableText).controller.text.trim();
      if (s.isNotEmpty) out.add('[field] $s');
    }
    return out;
  }

  bool showsText(String needle) =>
      visibleTexts().any((t) => t.contains(needle));

  /// Taps the widget showing [text] (the last match: overlays sit on top).
  Future<void> tapText(String text) => tap(find.text(text, findRichText: true));

  /// Drags the screen up until [finder] is on screen.
  Future<void> scrollUntil(Finder finder, {int maxDrags = 12}) async {
    for (var i = 0; i < maxDrags; i++) {
      if (finder.hitTestable().evaluate().isNotEmpty) return;
      await tester.dragFrom(const Offset(200, 600), const Offset(0, -250));
      await settle(rounds: 3);
    }
    if (finder.hitTestable().evaluate().isEmpty) {
      fail(
        'Never scrolled into view: ${finder.describeMatch(Plurality.one)}\n'
        'Visible text:\n  ${visibleTexts().join('\n  ')}',
      );
    }
  }

  /// Taps the control whose accessibility label is [label] (icon buttons).
  Future<void> tapLabel(String label) => tap(find.bySemanticsLabel(label));

  /// Taps what a finger would reach: the last match that is hit-testable
  /// (screens keep invisible copies for layout and cross-fades, e.g. a
  /// label under an IgnorePointer), scrolling it into view first.
  Future<void> tap(Finder finder) async {
    await untilFound(finder);
    var hit = finder.hitTestable();
    if (hit.evaluate().isEmpty) {
      await tester.ensureVisible(finder.last);
      await tester.pump();
      hit = finder.hitTestable();
    }
    // A route that is still animating in ignores pointers: wait until the
    // target can actually receive the tap.
    // Up to a few seconds: a label under a decorative overlay (an image
    // card's gradient) is never itself hit-testable, yet its card takes the
    // tap; then tap where it is, as a finger would.
    final watch = Stopwatch()..start();
    while (hit.evaluate().isEmpty &&
        watch.elapsed < const Duration(seconds: 4)) {
      await settle(rounds: 2);
      hit = finder.hitTestable();
    }
    final target = hit.evaluate().isNotEmpty ? hit.last : finder.last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pump();
  }

  /// Types into the [index]th editable field on screen.
  Future<void> type(String text, {int index = 0}) async {
    final field = find.byType(EditableText);
    await untilFound(field);
    await tester.enterText(field.at(index), text);
    await tester.pump();
  }

  /// Captures the whole screen to `test_e2e/screens/<name>.png` with the
  /// real fonts and shadows.
  Future<void> screenshot(String name) async {
    await tester.pump(const Duration(milliseconds: 400));
    final element = tester.element(find.byType(WidgetsApp).first);
    await tester.runAsync(() async {
      final image = await captureImage(element);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      Directory(screensDir).createSync(recursive: true);
      File('$screensDir/$name.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  /// Fails if a layout overflowed or any exception reached the framework.
  void expectCleanFrame() {
    final error = tester.takeException();
    expect(error, isNull, reason: 'Framework error on ${location()}');
  }

  /// Tears the app down so no timer outlives the test, and restores the
  /// painting flag flutter_test checks at the end.
  Future<void> dispose() async {
    await tester.pumpWidget(const SizedBox());
    await settle(rounds: 2);
    // Images loaded over HTTP (signed photo URLs) leave dart:io's idle
    // connection timer (15 s) in the fake clock; let it run out.
    await tester.pump(const Duration(seconds: 20));
    debugDisableShadows = true;
    _semantics?.dispose();
    _semantics = null;
    unawaited(connectivity.close());
    await disposeClient(tester, client);
  }
}

/// Disposes a Supabase client without letting a stuck teardown (the JSON
/// isolate, a realtime socket that never opened) hang the test.
Future<void> disposeClient(WidgetTester tester, SupabaseClient client) =>
    tester.runAsync(
      () => client.dispose().timeout(
        const Duration(seconds: 2),
        onTimeout: () {},
      ),
    );

/// Lets real sockets work inside widget tests (flutter_test answers every
/// HTTP request with 400 otherwise).
void allowRealNetwork() {
  HttpOverrides.global = null;
  debugPaintSizeEnabled = false;
}
