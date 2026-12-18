// The README's motion, captured from the app itself: the real screens, widgets
// and animation curves over the test suite's in-memory fixtures, one PNG per
// frame. tool/readme/compose.py turns the frames into docs/media/*.gif.
//
//   flutter test --no-pub tool/readme/capture_test.dart
//   python3 tool/readme/compose.py
//
// Frames go to build/readme/<scene>/; taps.json says where the finger was.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/auth/presentation/welcome_screen.dart';
import 'package:atcha/features/guides/presentation/guide_session_screen.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/play_catalog.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/question/presentation/answer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/fakes/activity_fixtures.dart';
import '../../test/fakes/cast_faces.dart';
import '../../test/fakes/daily_ritual_harness.dart';
import '../../test/fakes/fake_answer_repository.dart';
import '../../test/fakes/fake_play_repository.dart';
import '../../test/fakes/flow_test_kit.dart';
import '../../test/fakes/play_showcase.dart';
import '../../test/fakes/spoken_guides.dart';
import '../../test/features/play/play_test_harness.dart';
import '../../test/features/play/warmup_formats_test.dart'
    show heartsRound, ladderRound;
import '../../test/helpers/golden.dart';
import '../../test/helpers/pump.dart';

/// 25 frames a second: GIF delays are whole hundredths.
const _frame = Duration(milliseconds: 40);

class Reel {
  Reel(this.tester, this.name)
    : _dir = Directory('build/readme/$name') {
    if (_dir.existsSync()) _dir.deleteSync(recursive: true);
    _dir.createSync(recursive: true);
  }

  final WidgetTester tester;
  final String name;
  final Directory _dir;
  final _taps = <Map<String, Object>>[];
  int _n = 0;

  Future<void> _shoot() async {
    RenderObject node = tester.renderObject(find.byType(MaterialApp));
    while (!node.isRepaintBoundary) {
      node = node.parent!;
    }
    final layer = node.debugLayer! as OffsetLayer;
    final bounds = node.paintBounds;
    final n = '${_n++}'.padLeft(4, '0');
    await tester.runAsync(() async {
      final image = await layer.toImage(bounds);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('${_dir.path}/$n.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  /// Lets the screen run for [ms], keeping every frame.
  Future<void> roll(int ms) async {
    for (var t = 0; t < ms; t += _frame.inMilliseconds) {
      await tester.pump(_frame);
      await _shoot();
    }
  }

  Future<void> tap(Finder f) async {
    final at = tester.getCenter(f);
    _taps.add({'frame': _n, 'x': at.dx, 'y': at.dy});
    await roll(160);
    await tester.tapAt(at);
    await tester.pump();
  }

  Future<void> swipeLeft(Finder f) async {
    final from = tester.getCenter(f) + const Offset(110, 0);
    final g = await tester.startGesture(from);
    for (var i = 1; i <= 7; i++) {
      await g.moveBy(const Offset(-34, 0));
      _taps.add({'frame': _n, 'x': from.dx - 34 * i, 'y': from.dy, 'drag': 1});
      await roll(40);
    }
    await g.up();
  }

  void done() => File('${_dir.path}/taps.json').writeAsStringSync(
    jsonEncode({'frames': _n, 'taps': _taps}),
  );
}

final _games = PlayCatalog.fromJson({
  'is_premium': true,
  'free_games_per_day': 2,
  'games': [
    for (final (id, title, size) in [
      ('merdiven', 'Merdiven', 2),
      ('fark_ettim', 'Fark Ettim', 3),
    ])
      {
        'id': id,
        'title': {'tr': title},
        'subtitle': {'tr': ''},
        'mode': 'match',
        'round_size': size,
        'packs': const <Object?>[],
      },
  ],
});

void main() {
  void scene(String name, Future<void> Function(WidgetTester, Reel) body) =>
      testWidgets(name, (tester) async {
        try {
          final reel = Reel(tester, name);
          await body(tester, reel);
          reel.done();
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 3));
        } finally {
          debugDisableShadows = true;
        }
      });

  scene('reveal', (tester, reel) async {
    const s = Fixtures.status;
    final item = Fixtures.text(
      status: s(my: true, partner: true, revealed: true),
    );
    final env = RitualEnv(
      answers: FakeAnswerRepository(
        items: {item.id: item},
        answers: [Fixtures.myText1(), Fixtures.partnerText1()],
      ),
    );
    await env.init();
    await pumpScreen(
      tester,
      env.scope(const AnswerScreen(itemId: 'item-1'), more: castFaces()),
      forGolden: true,
    );
    await precacheCastFaces(tester);
    await tester.pump(const Duration(seconds: 1));
    await reel.roll(900);
    await reel.tap(find.text('Cevapları aç'));
    await reel.roll(2400);
  });

  Future<void> warmup(WidgetTester tester, GameSession round) async {
    final kit = PlayKit(
      play: FakePlayRepository(catalog: _games, sessions: {'act-1': round}),
    )..extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    await precacheCastFaces(tester);
    await tester.pump(const Duration(seconds: 1));
  }

  scene('ladder', (tester, reel) async {
    await warmup(tester, ladderRound());
    await reel.roll(600);
    for (final rung in [
      'Deniz kenarı',
      'Uzun bir kahvaltı',
      'Evde film',
      'Eşe dosta uğramak',
    ]) {
      await reel.tap(find.text(rung));
      await reel.roll(640);
    }
    await reel.roll(700);
  });

  scene('hearts', (tester, reel) async {
    await warmup(tester, heartsRound());
    await reel.roll(600);
    for (final heart in [4, 5, 3]) {
      await reel.tap(find.byKey(ValueKey('heart-$heart')));
      await reel.roll(1200);
    }
    await reel.roll(400);
  });

  scene('journey', (tester, reel) async {
    const activity = 'guide-act-1';
    final kit = PlayKit.showcase()..extra = castFaces();
    final session = SpokenGuides.session(SpokenGuides.mirror);
    kit.guides!.sessions[activity] = session;
    for (final item in PlayShowcase.itemsOf(session)) {
      kit.answers.put(item);
    }
    await pumpPlay(
      tester,
      kit,
      const GuideSessionScreen(activityId: activity),
      forGolden: true,
    );
    await precacheCastFaces(tester);
    await settleImages(tester);
    await tester.pump(const Duration(seconds: 1));
    await reel.roll(1300);
    await reel.tap(find.text('Hazırız'));
    await settleImages(tester);
    await reel.roll(1600);
    await reel.tap(find.text('Konuştuk'));
    await settleImages(tester);
    await reel.roll(900);
    await reel.tap(find.byKey(const ValueKey('heart-4')));
    await reel.roll(1300);
  });

  for (final (look, variant) in [
    ('wine', AtchaThemeVariant.red),
    ('sun', AtchaThemeVariant.yellow),
  ]) {
    scene('welcome_$look', (tester, reel) async {
      await pumpFlow(
        tester,
        const WelcomeScreen(),
        FlowFakes(),
        variant: variant,
        forGolden: true,
      );
      await settleImages(tester, finishArtFade: true);
      await reel.roll(1000);
      for (var page = 0; page < 3; page++) {
        await reel.swipeLeft(find.byType(PageView).first);
        await settleImages(tester);
        await reel.roll(1400);
      }
    });
  }
}
