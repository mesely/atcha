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

class _Capsules implements CapsuleRepository {
  _Capsules({this.mine, this.partner, this.opened = const []});

  final CapsuleInfo? mine;
  final CapsuleInfo? partner;
  final List<OpenedCapsule> opened;

  CapsuleState get _state => CapsuleState(
    today: DateTime(2026, 10, 14),
    mine: mine,
    partner: partner,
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
          await kit.wrap(const MemoryDetailScreen(memoryId: 'm-1')),
          device: AtchaDevice.standard.withHeight(1300),
          variant: variant,
          forGolden: true,
        );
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
          await kit.wrap(const MemoryDetailScreen(memoryId: 'm-2')),
          device: AtchaDevice.standard.withHeight(1000),
          variant: variant,
          forGolden: true,
        );
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'memory_detail_words_$name');
      }, tags: 'golden');

      testWidgets('editor, new', (tester) async {
        await pumpScreen(
          tester,
          await SpaceKit().wrap(const MemoryEditorScreen()),
          device: AtchaDevice.standard.withHeight(1400),
          variant: variant,
          forGolden: true,
        );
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
              capsuleRepositoryProvider.overrideWithValue(_Capsules()),
            ],
            child: const CapsuleScreen(),
          ),
          device: AtchaDevice.standard.withHeight(1300),
          variant: variant,
          forGolden: true,
        );
        await _settle(tester);
        await tester.tap(find.byKey(const ValueKey('capsule-write')));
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
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _golden(tester, 'capsule_sealed_$name');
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
