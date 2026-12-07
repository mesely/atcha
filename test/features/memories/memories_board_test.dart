import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/domain/memory_streak.dart';
import 'package:atcha/features/memories/presentation/memories_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'memories_test.dart' show SpaceKit;

Memory _m(
  String id,
  DateTime on,
  MemoryCategory category,
  String title,
) => Memory(
  id: id,
  title: title,
  happenedOn: on,
  category: category,
  createdBy: TestSessions.me,
  photos: const [],
);

/// The board's Geçmiş frame: October with a big plate and two small ones,
/// September with three.
SpaceKit boardKit() {
  final kit = SpaceKit();
  kit.memories.memories
    ..clear()
    ..addAll({
      'm-3': _m(
        'm-3',
        DateTime(2026, 10, 12),
        MemoryCategory.moment,
        'Balkonda kahve',
      ),
      'd-1': _m('d-1', DateTime(2026, 10, 9), MemoryCategory.date, 'Moda'),
      'm-4': _m(
        'm-4',
        DateTime(2026, 10, 3),
        MemoryCategory.other,
        'Annemin mektubu',
      ),
      't-1': _m('t-1', DateTime(2026, 9, 28), MemoryCategory.trip, 'Kaş'),
      'm-5': _m(
        'm-5',
        DateTime(2026, 9, 21),
        MemoryCategory.moment,
        'Yağmurda yürüyüş',
      ),
      'h-1': _m(
        'h-1',
        DateTime(2026, 9, 14),
        MemoryCategory.milestone,
        'Yeni evin anahtarı',
      ),
    });
  return kit;
}

void main() {
  installTolerantGoldenComparator();

  for (final (variant, name) in [
    (AtchaThemeVariant.red, 'red'),
    (AtchaThemeVariant.yellow, 'yellow'),
  ]) {
    testWidgets('gecmis board frame, $name', (tester) async {
      final kit = boardKit();
      await pumpScreen(
        tester,
        await kit.wrap(const MemoriesScreen()),
        variant: variant,
        forGolden: true,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await settleImages(tester, finishArtFade: true);
      await boardShot(tester, 'gecmis-$name');
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/gecmis_$name.png'),
      ).whenComplete(() => debugDisableShadows = true);
    }, tags: 'golden');
  }

  for (final (variant, name) in [
    (AtchaThemeVariant.red, 'red'),
    (AtchaThemeVariant.yellow, 'yellow'),
  ]) {
    testWidgets('gecmis, this week still open, $name', (tester) async {
      final kit = boardKit();
      kit.memories.streak = MemoryStreak(
        weeks: 4,
        thisWeek: false,
        weekStart: DateTime(2026, 9, 28),
        recent: const [false, true, true, true, true, false],
      );
      await pumpScreen(
        tester,
        await kit.wrap(const MemoriesScreen()),
        device: AtchaDevice.standard.withHeight(1000),
        variant: variant,
        forGolden: true,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('4 haftadır her hafta bir anı'), findsOneWidget);
      expect(find.byKey(const ValueKey('memory-week-add')), findsOneWidget);
      expect(find.byKey(const ValueKey('memories-prompt')), findsNothing);
      await settleImages(tester, finishArtFade: true);
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/gecmis_week_open_$name.png'),
      ).whenComplete(() => debugDisableShadows = true);
    }, tags: 'golden');
  }
}
