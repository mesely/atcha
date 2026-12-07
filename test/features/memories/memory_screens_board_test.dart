import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/capsule/capsule_data.dart';
import 'package:atcha/features/capsule/capsule_screen.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/presentation/memory_detail_screen.dart';
import 'package:atcha/features/memories/presentation/memory_editor_screen.dart';
import 'package:atcha/features/memories/presentation/photo_viewer_screen.dart';
import 'package:atcha/features/saved/presentation/saved_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/biz_fixtures.dart';
import '../../fakes/cast_faces.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_us_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import '../us/us_test_harness.dart';
import 'memories_test.dart' show SpaceKit;

/// The secondary screens of Geçmiş, Biz and Ayarlar in the Atölye language
/// (no board frame of their own), in the wine look and the daylight look.
const _looks = [
  (AtchaThemeVariant.red, 'red'),
  (AtchaThemeVariant.yellow, 'yellow'),
];

Future<void> _golden(WidgetTester tester, String name) async {
  await settleImages(tester, finishArtFade: true);
  await boardShot(tester, name.replaceAll('_', '-'));
  await expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/$name.png'),
  ).whenComplete(() => debugDisableShadows = true);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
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

class _Capsules implements CapsuleRepository {
  _Capsules({this.mine, this.partner, this.opened = const []});

  final CapsuleInfo? mine;
  final CapsuleInfo? partner;
  final List<OpenedCapsule> opened;

  CapsuleState get _state => CapsuleState(
    today: DateTime(2026, 10, 14),
    mine: mine,
    partner: partner,
    sealed: _sealedOf(mine, partner),
    opened: opened,
  );

  @override
  Future<CapsuleState> state() async => _state;

  @override
  Future<CapsuleState> seal({
    required String coupleId,
    required String body,
    required DateTime opensOn,
    ProcessedPhoto? photo,
  }) async => _state;

  @override
  Future<CapsuleState> delete(String id) async => _state;

  @override
  Future<CapsuleState> open(String id, String memoryTitle) async => _state;
}

void main() {
  installTolerantGoldenComparator();

  for (final (variant, name) in _looks) {
    group('memory screens, $name', () {
      testWidgets('detail with photos', (tester) async {
        final kit = SpaceKit();
        await pumpScreen(
          tester,
          await kit.wrap(
            const MemoryDetailScreen(memoryId: 'm-1'),
            extra: castFaces(),
          ),
          device: AtchaDevice.standard.withHeight(1300),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'memory_detail_$name');
      }, tags: 'golden');

      testWidgets('detail, words only', (tester) async {
        final kit = SpaceKit();
        kit.memories.memories['m-2'] = Memory(
          id: 'm-2',
          title: 'Balkonda çay',
          body: 'Sabaha kadar konuştuk, çay soğudu, kimse kalkmak istemedi.',
          happenedOn: DateTime(2026, 9, 21),
          locationLabel: 'Moda',
          category: MemoryCategory.moment,
          createdBy: TestSessions.me,
          photos: const [],
        );
        await pumpScreen(
          tester,
          await kit.wrap(
            const MemoryDetailScreen(memoryId: 'm-2'),
            extra: castFaces(),
          ),
          device: AtchaDevice.standard.withHeight(1000),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'memory_detail_words_$name');
      }, tags: 'golden');

      testWidgets('editor, new', (tester) async {
        await pumpScreen(
          tester,
          await SpaceKit().wrap(const MemoryEditorScreen(), extra: castFaces()),
          device: AtchaDevice.standard.withHeight(1400),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'memory_editor_new_$name');
      }, tags: 'golden');

      testWidgets('saved', (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: usOverrides(
              session: UsFixtures.richSession(),
              repository: FakeUsRepository(),
              prefs: await testPrefs(),
              saved: FakeSavedItemsRepository(items: BizFixtures.savedItems()),
            ),
            child: const SavedScreen(),
          ),
          device: AtchaDevice.standard.withHeight(1500),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'saved_$name');
      }, tags: 'golden');

      testWidgets('saved, empty', (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: usOverrides(
              session: UsFixtures.richSession(),
              repository: FakeUsRepository(),
              prefs: await testPrefs(),
              saved: FakeSavedItemsRepository(items: []),
            ),
            child: const SavedScreen(),
          ),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'saved_empty_$name');
      }, tags: 'golden');

      testWidgets('capsule, writing', (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit().overrides(),
              ...castFaces(),
              capsuleRepositoryProvider.overrideWithValue(_Capsules()),
            ],
            child: const CapsuleScreen(),
          ),
          device: AtchaDevice.standard.withHeight(1300),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        await tester.tap(find.byKey(const ValueKey('capsule-write')));
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'capsule_write_$name');
      }, tags: 'golden');

      testWidgets('capsule, sealed and ready', (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit().overrides(),
              ...castFaces(),
              capsuleRepositoryProvider.overrideWithValue(
                _Capsules(
                  mine: CapsuleInfo(
                    id: 'm1',
                    opensOn: DateTime(2027, 10, 14),
                    hasPhoto: true,
                    ready: false,
                    daysLeft: 365,
                  ),
                  partner: const CapsuleInfo(
                    id: 'p1',
                    opensOn: null,
                    hasPhoto: false,
                    ready: true,
                    daysLeft: 0,
                  ),
                  opened: const [OpenedCapsule(id: 'o1', mine: true)],
                ),
              ),
            ],
            child: const CapsuleScreen(),
          ),
          device: AtchaDevice.standard.withHeight(1100),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'capsule_sealed_$name');
      }, tags: 'golden');

      testWidgets('capsule, both sealed', (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              ...await PlayKit().overrides(),
              ...castFaces(),
              capsuleRepositoryProvider.overrideWithValue(
                _Capsules(
                  mine: CapsuleInfo(
                    id: 'm1',
                    opensOn: DateTime(2027, 2, 14),
                    hasPhoto: true,
                    ready: false,
                    daysLeft: 123,
                  ),
                  partner: CapsuleInfo(
                    id: 'p1',
                    opensOn: DateTime(2026, 12, 24),
                    hasPhoto: false,
                    ready: false,
                    daysLeft: 71,
                  ),
                ),
              ),
            ],
            child: const CapsuleScreen(),
          ),
          variant: variant,
          forGolden: true,
        );
        await precacheCastFaces(tester);
        await _settle(tester);
        expect(find.textContaining('24 Aralık’ta açılır'), findsOneWidget);
        expect(find.textContaining('14 Şubat 2027’de açılır'), findsOneWidget);
        expect(find.byKey(const ValueKey('capsule-write')), findsNothing);
        // Each capsule wears its author's own face: Selman (you) Selo,
        // Hilal Hilo. Only your own row has the small menu.
        expect(
          faceAssetBeside(tester, 'Sen yazdın'),
          'assets/atcha/cast/avatar_selo.webp',
        );
        expect(
          faceAssetBeside(tester, 'Hilal yazdı'),
          'assets/atcha/cast/avatar_hilo.webp',
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('capsule-mine')),
            matching: find.byKey(const ValueKey('capsule-more')),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await _golden(tester, 'capsule_list_$name');
      }, tags: 'golden');
    });
  }

  testWidgets('photo viewer is a dark room in both looks', (tester) async {
    await pumpScreen(
      tester,
      await SpaceKit().wrap(const PhotoViewerScreen(memoryId: 'm-1', index: 1)),
      variant: AtchaThemeVariant.yellow,
      forGolden: true,
    );
    await _settle(tester);
    expect(tester.takeException(), isNull);
    await _golden(tester, 'photo_viewer_yellow');
  }, tags: 'golden');
}
