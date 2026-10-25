// A device build of the real app against the screenshot world (in-memory
// fakes, fixture photos), driving itself through the tabs and printing frame
// timings. For profiling on a phone only: never part of a release.
//
//   flutter build ios --profile -t tool/showcase/main.dart ...
//
// The photos are bundled as assets by a temporary pubspec entry
// (tool/showcase/README.md).
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/app/app.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../screens_test/support/fixture_http.dart';
import '../../screens_test/support/world.dart';

final _frames = <FrameTiming>[];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Photos from the bundle into a temp folder the fixture server reads.
  final tmp = await getTemporaryDirectory();
  final photos = Directory('${tmp.path}/photos')..createSync(recursive: true);
  for (final name in const [
    'beach.jpg',
    'cat.jpg',
    'city_lights.jpg',
    'coffee.jpg',
    'mountains.jpg',
    'stars.jpg',
    'sunset_sea.jpg',
  ]) {
    try {
      final data = await rootBundle.load('screens_test/fixtures/photos/$name');
      File('${photos.path}/$name').writeAsBytesSync(data.buffer.asUint8List());
    } on Object {
      // A missing photo only shows a placeholder.
    }
  }
  HttpOverrides.global = FixtureHttpOverrides(photos);
  final world = ScreenWorld.couple();
  final overrides = await world.overrides();
  SchedulerBinding.instance.addTimingsCallback(_frames.addAll);
  runApp(ProviderScope(overrides: overrides, child: const AtchaApp()));
  unawaited(_autopilot());
}

// ── autopilot ──────────────────────────────────────────────────────────────

int _pointer = 1;

ui.FlutterView get _view => ui.PlatformDispatcher.instance.views.first;
Size get _size => _view.physicalSize / _view.devicePixelRatio;
double get _bottomInset => _view.padding.bottom / _view.devicePixelRatio;

Future<void> _tap(Offset p) async {
  final id = _pointer++;
  GestureBinding.instance.handlePointerEvent(
    PointerDownEvent(pointer: id, position: p),
  );
  await Future<void>.delayed(const Duration(milliseconds: 60));
  GestureBinding.instance.handlePointerEvent(
    PointerUpEvent(pointer: id, position: p),
  );
}

Future<void> _swipe(Offset from, Offset to, {int steps = 24}) async {
  final id = _pointer++;
  GestureBinding.instance.handlePointerEvent(
    PointerDownEvent(pointer: id, position: from),
  );
  var last = from;
  for (var i = 1; i <= steps; i++) {
    final t = i / steps;
    final p = Offset.lerp(from, to, t)!;
    GestureBinding.instance.handlePointerEvent(
      PointerMoveEvent(pointer: id, position: p, delta: p - last),
    );
    last = p;
    await Future<void>.delayed(const Duration(milliseconds: 14));
  }
  GestureBinding.instance.handlePointerEvent(
    PointerUpEvent(pointer: id, position: to),
  );
  await Future<void>.delayed(const Duration(milliseconds: 700));
}

Offset _tab(int i) {
  final s = _size;
  final x = s.width * 0.06 + s.width * 0.88 * (i + 0.5) / 5;
  final y = s.height - _bottomInset - 8 - 36;
  return Offset(x, y);
}

Future<void> _scrollAround() async {
  final s = _size;
  final x = s.width / 2;
  for (var i = 0; i < 3; i++) {
    await _swipe(Offset(x, s.height * 0.75), Offset(x, s.height * 0.25));
  }
  for (var i = 0; i < 3; i++) {
    await _swipe(Offset(x, s.height * 0.3), Offset(x, s.height * 0.78));
  }
}

String _phase(String name, List<FrameTiming> f) {
  if (f.isEmpty) return 'PERF $name: no frames';
  double ms(Duration d) => d.inMicroseconds / 1000;
  double pct(List<double> v, double p) {
    final s = [...v]..sort();
    return s[((s.length - 1) * p).round()];
  }

  final build = [for (final t in f) ms(t.buildDuration)];
  final raster = [for (final t in f) ms(t.rasterDuration)];
  final total = [for (final t in f) ms(t.totalSpan)];
  final jank = total.where((v) => v > 16.7).length;
  final bad = total.where((v) => v > 33.4).length;
  String r(double v) => v.toStringAsFixed(1);
  return 'PERF $name frames=${f.length} '
      'build p50=${r(pct(build, .5))} p90=${r(pct(build, .9))} max=${r(pct(build, 1))} | '
      'raster p50=${r(pct(raster, .5))} p90=${r(pct(raster, .9))} max=${r(pct(raster, 1))} | '
      'total p90=${r(pct(total, .9))} p99=${r(pct(total, .99))} '
      'slow(>16.7)=$jank slower(>33)=$bad';
}

Future<void> _log(String line) async {
  debugPrint(line);
  try {
    final dir = await getApplicationDocumentsDirectory();
    await File('${dir.path}/perf.txt')
        .writeAsString('$line\n', mode: FileMode.append);
  } on Object catch (_) {}
}

Future<void> _phaseRun(String name, Future<void> Function() body) async {
  _frames.clear();
  await body();
  await Future<void>.delayed(const Duration(milliseconds: 400));
  unawaited(_log(_phase(name, List.of(_frames))));
}

Future<void> _autopilot() async {
  await Future<void>.delayed(const Duration(seconds: 6));
  unawaited(_log('PERF start $_size inset=$_bottomInset'));
  await _phaseRun(
    'idle',
    () => Future<void>.delayed(const Duration(seconds: 2)),
  );
  await _phaseRun('today-scroll', _scrollAround);
  const names = ['play', 'discuss', 'timeline', 'us'];
  for (var i = 1; i <= 4; i++) {
    await _phaseRun('${names[i - 1]}-open', () async {
      await _tap(_tab(i));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await _phaseRun('${names[i - 1]}-scroll', _scrollAround);
  }
  await _phaseRun('tab-switching', () async {
    for (var round = 0; round < 3; round++) {
      for (var i = 0; i < 5; i++) {
        await _tap(_tab(i));
        await Future<void>.delayed(const Duration(milliseconds: 650));
      }
    }
  });
  unawaited(_log('PERF DONE'));
}
