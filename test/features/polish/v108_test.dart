import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:atcha/core/app_version.dart';
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/capsule/capsule_data.dart';
import 'package:atcha/features/capsule/capsule_screen.dart';
import 'package:atcha/features/capsule/capsule_topics.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/presentation/widgets/busy_button.dart';
import 'package:atcha/features/year/year_data.dart';
import 'package:atcha/features/year/year_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

Future<void> preview(WidgetTester tester, String name) async {
  // Decode the art first so the picture shows what the phone shows.
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final a in [
      AtchaArtwork.capsuleSealed,
      AtchaArtwork.capsuleOpened,
      AtchaArtwork.yearInReview,
    ]) {
      for (final v in AtchaThemeVariant.values) {
        await precacheImage(AssetImage(a.assetFor(v)), context);
      }
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/previews/v108-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> reveal(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 12 && f.hitTestable().evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('the version shown in Settings is the pubspec version', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line, contains(appVersionName));
  });

  for (final theme in [AtchaThemeVariant.red, AtchaThemeVariant.yellow]) {
    group('1.0.8 capsule and year ${theme.name}', () {
      testWidgets('capsule: write, seal after a confirmation, delete', (
        tester,
      ) async {
        final repo = _FakeCapsules();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              capsuleRepositoryProvider.overrideWithValue(repo),
            ],
            child: const CapsuleScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await preview(tester, 'capsule-empty-${theme.name}');
        await tester.tap(find.byKey(const ValueKey('capsule-write')));
        await tester.pump(const Duration(milliseconds: 100));
        // Nothing can be sealed without words and a date.
        BusyAtButton sealButton() => tester.widget<BusyAtButton>(
          find.byKey(const ValueKey('capsule-seal')),
        );
        await reveal(tester, find.byKey(const ValueKey('capsule-seal')));
        expect(sealButton().onPressed, isNull);
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('capsule-body')),
            matching: find.byType(TextField),
          ),
          'Bir yıl sonra bunu birlikte okuyalım.',
        );
        await tester.pump();
        expect(find.text('37 / 1000'), findsOneWidget);
        await reveal(tester, find.byKey(const ValueKey('capsule-photo')));
        await preview(tester, 'capsule-write-${theme.name}');
        final preset = find.textContaining('1 yıl');
        await reveal(tester, preset);
        await tester.tap(preset);
        await tester.pump();
        expect(
          find.byKey(const ValueKey('capsule-chosen-date')),
          findsOneWidget,
        );
        await reveal(tester, find.byKey(const ValueKey('capsule-seal')));
        expect(sealButton().onPressed, isNotNull);
        await tester.tap(find.byKey(const ValueKey('capsule-seal')));
        await tester.pump(const Duration(milliseconds: 200));
        // The confirmation says it cannot be edited.
        expect(find.textContaining('değiştiremezsin'), findsOneWidget);
        await tester.tap(find.text('Kapsülü kapat').last);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(repo.sealedBody, 'Bir yıl sonra bunu birlikte okuyalım.');
        expect(find.byKey(const ValueKey('capsule-mine')), findsOneWidget);
        expect(find.textContaining('açılır'), findsOneWidget);
        // The body is not on the screen again: sealed means sealed.
        expect(find.textContaining('birlikte okuyalım'), findsNothing);
        await preview(tester, 'capsule-sealed-${theme.name}');
        // Deleting sits behind the row's small menu.
        await reveal(tester, find.byKey(const ValueKey('capsule-more')));
        await tester.tap(find.byKey(const ValueKey('capsule-more')));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        expect(find.byKey(const ValueKey('capsule-delete')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('capsule-delete')));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        expect(find.text('Kapsül silinsin mi?'), findsOneWidget);
        await tester.tap(find.text('Kapsülü sil').last);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(repo.deleted, isTrue);
        expect(find.byKey(const ValueKey('capsule-mine')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('capsule: a suggested topic heads the letter', (
        tester,
      ) async {
        final repo = _FakeCapsules();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              capsuleRepositoryProvider.overrideWithValue(repo),
            ],
            child: const CapsuleScreen(write: true, topic: 1),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        final (title, prompt) = capsuleTopicsTr[1];
        expect(find.byKey(const ValueKey('capsule-topic-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('capsule-topic-own')), findsOneWidget);
        expect(find.text(prompt), findsOneWidget);
        await preview(tester, 'capsule-topic-${theme.name}');
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('capsule-body')),
            matching: find.byType(TextField),
          ),
          'Bunu okurken yine gülüyor olalım.',
        );
        await tester.pump();
        final preset = find.textContaining('1 yıl');
        await reveal(tester, preset);
        await tester.tap(preset);
        await tester.pump();
        await reveal(tester, find.byKey(const ValueKey('capsule-seal')));
        await tester.tap(find.byKey(const ValueKey('capsule-seal')));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text('Kapsülü kapat').last);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(repo.sealedBody, '$title\n\nBunu okurken yine gülüyor olalım.');
        expect(tester.takeException(), isNull);
      });

      testWidgets('capsule: your own topic', (tester) async {
        final repo = _FakeCapsules();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              capsuleRepositoryProvider.overrideWithValue(repo),
            ],
            child: const CapsuleScreen(write: true),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          find.byKey(const ValueKey('capsule-topic-own-field')),
          findsNothing,
        );
        await tester.tap(find.byKey(const ValueKey('capsule-topic-own')));
        await tester.pump();
        expect(
          find.byKey(const ValueKey('capsule-topic-own-field')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('capsule: the day comes, both can be opened', (tester) async {
        final repo = _FakeCapsules()
          ..mine = const CapsuleInfo(
            id: 'm1',
            opensOn: null,
            hasPhoto: false,
            ready: true,
            daysLeft: 0,
          )
          ..partner = const CapsuleInfo(
            id: 'p1',
            opensOn: null,
            hasPhoto: true,
            ready: true,
            daysLeft: 0,
          );
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              capsuleRepositoryProvider.overrideWithValue(repo),
            ],
            child: const CapsuleScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.byKey(const ValueKey('capsule-open-mine')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('capsule-open-partner')),
          findsOneWidget,
        );
        await preview(tester, 'capsule-ready-${theme.name}');
        await tester.tap(find.byKey(const ValueKey('capsule-open-mine')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(repo.opened, ['m1']);
        expect(repo.openTitle, 'Zaman kapsülü');
        expect(tester.takeException(), isNull);
      });

      testWidgets('year: cards, a share that carries only figures', (
        tester,
      ) async {
        final sharer = _FakeSharer();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              yearRepositoryProvider.overrideWithValue(_FakeYear()),
              yearSharerProvider.overrideWithValue(sharer),
            ],
            child: const YearScreen(preview: true),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        // The book first, then the year's figures on cards: the year over the
        // title, and again as the first card's big number.
        expect(find.byKey(const ValueKey('year-book')), findsOneWidget);
        expect(find.text('2026'), findsNWidgets(2));
        expect(find.text('Birlikte 497 gün'), findsOneWidget);
        await preview(tester, 'year-cover-${theme.name}');
        await tester.drag(
          find.byKey(const ValueKey('year-pages')),
          const Offset(-500, 0),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('1.284'), findsOneWidget);
        await preview(tester, 'year-answers-${theme.name}');
        await reveal(tester, find.byKey(const ValueKey('year-share')));
        await tester.tap(find.byKey(const ValueKey('year-share')));
        // The card is rendered to a picture off the frame: wait for it, up
        // to a few seconds (a loaded machine takes longer than 400 ms).
        for (var i = 0; i < 30 && sharer.png == null; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(sharer.png, isNotNull);
        expect(sharer.png!.length, greaterThan(1000));
        expect(sharer.text, 'Atcha HS ile bizim yılımız');
        expect(tester.takeException(), isNull);
      });
    });
  }
}

/// Both people's sealed capsules, as `capsule_json` lists them.
List<CapsuleInfo> _sealedOf(CapsuleInfo? mine, CapsuleInfo? partner) =>
    [
      for (final (c, own) in [(mine, true), (partner, false)])
        if (c != null && c.sealed)
          CapsuleInfo(
            id: c.id,
            opensOn: c.opensOn,
            hasPhoto: c.hasPhoto,
            ready: c.ready,
            daysLeft: c.daysLeft,
            mine: own,
          ),
    ]..sort(
      (a, b) => a.opensOn == null || b.opensOn == null
          ? 0
          : a.opensOn!.compareTo(b.opensOn!),
    );

class _FakeCapsules implements CapsuleRepository {
  CapsuleInfo? mine;
  CapsuleInfo? partner;
  String? sealedBody;
  bool deleted = false;
  final opened = <String>[];
  String? openTitle;

  CapsuleState _state({String? openedId}) => CapsuleState(
    today: DateTime(2026, 10, 14),
    mine: mine,
    partner: partner,
    sealed: _sealedOf(mine, partner),
    openedId: openedId,
  );

  @override
  Future<CapsuleState> state() async => _state();

  @override
  Future<CapsuleState> seal({
    required String coupleId,
    required String body,
    required DateTime opensOn,
    ProcessedPhoto? photo,
  }) async {
    sealedBody = body;
    mine = CapsuleInfo(
      id: 'm1',
      opensOn: opensOn,
      hasPhoto: photo != null,
      ready: false,
      daysLeft: 365,
    );
    return _state();
  }

  @override
  Future<CapsuleState> delete(String id) async {
    deleted = true;
    mine = null;
    return _state();
  }

  @override
  Future<CapsuleState> open(String id, String memoryTitle) async {
    opened.add(id);
    openTitle = memoryTitle;
    return _state();
  }
}

class _FakeYear implements YearRepository {
  @override
  Future<YearInReview> load({bool preview = false}) async =>
      YearInReview.fromJson(const {
        'visible': true,
        'preview': true,
        'year': 2026,
        'days_together': 497,
        'days_this_year': 287,
        'answers': 1284,
        'answers_mine': 640,
        'rounds': 211,
        'top_games': [
          {
            'game': 'who_more',
            'n': 18,
            'title': {'tr': 'Hangimiz?'},
          },
        ],
        'weekly_games': 3,
        'memories': 14,
        'photos': 31,
        'active_days': 190,
        'best_streak': 23,
        'busiest_weekday': 6,
        'busiest_month': 9,
      });
}

class _FakeSharer implements YearSharer {
  Uint8List? png;
  String? text;

  @override
  Future<void> sharePng(
    String fileName,
    Uint8List png,
    String text, {
    Rect? origin,
  }) async {
    this.png = png;
    this.text = text;
  }
}
