import 'dart:io';

import 'package:atcha/design/art/art.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discuss_screen.dart';
import 'package:atcha/features/discuss/presentation/widgets/konus_row.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_discussion_repository.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Rows as `discussion_history` sends them for a real couple (Dec 2026):
/// a journey step and a round in "Yanımda" (a pack that shares another
/// topic's medallion), Today's warm-up round in "Takdir & Minnet" with the last thing
/// said, and a retired family ("Kaç Kalp?").
DiscussionSummary _row(
  String id, {
  required String kind,
  required String category,
  String? pack,
  String? gameType,
  Map<String, String>? title,
  int total = 3,
  int mine = 3,
  int partner = 3,
  Map<String, Object?>? last,
}) => DiscussionSummary.fromJson({
  'id': id,
  'kind': kind,
  'category': category,
  'daily_slot': kind == 'game' ? 'quiz' : null,
  'game_type_id': gameType,
  'title': title,
  'pack': pack == null
      ? null
      : {
          'id': pack,
          'title': {'tr': pack},
          'art': 'tea',
          'tone': 'deep',
        },
  'prompt': const {'tr': 'Hangimiz yeni bir saç kesimini daha önce fark eder?'},
  'day': '2026-12-06',
  'at': '2026-12-06T22:46:00Z',
  'total': total,
  'my_answered': mine,
  'partner_answered': partner,
  'revealed': mine == total && partner == total ? total : 0,
  'message_count': last == null ? 0 : 1,
  'reactions': const [],
  'last_message': ?last,
});

final _journey = _row(
  'g1',
  kind: 'guide',
  category: 'question',
  pack: 'yanimda',
  title: const {'tr': 'Mola zamanı'},
  total: 1,
  mine: 1,
  partner: 0,
);
final _ladder = _row(
  'g2',
  kind: 'game',
  category: 'game',
  pack: 'yanimda',
  gameType: 'merdiven',
  title: const {'tr': 'Merdiven'},
  partner: 0,
);
final _warmUp = _row(
  'g3',
  kind: 'game',
  category: 'quiz',
  pack: 'takdir_minnet',
  gameType: 'who_more',
  title: const {'tr': 'Hangimiz Daha...?'},
  last: const {'body': 'easy', 'mine': true, 'at': '2026-12-06T22:53:35Z'},
);
final _retired = _row(
  'g4',
  kind: 'game',
  category: 'quiz',
  gameType: 'kac_kalp',
  title: const {'tr': 'Kaç Kalp?'},
  mine: 0,
);

bool _shipped(String key) => File(topicMedal(key).$1).existsSync();

/// Lets the asset bundle answer (or fail), then builds what it answered.
Future<void> _loadImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
}

Iterable<String> _assetsShown(WidgetTester tester) => tester
    .widgetList<Image>(
      find.descendant(
        of: find.byType(KonusMedal),
        matching: find.byType(Image),
      ),
    )
    .map((i) => (i.image as AssetImage).assetName);

void main() {
  test('every kind medallion a row can fall back to is shipped', () {
    for (final s in [_journey, _ladder, _warmUp, _retired]) {
      expect(_shipped(konusKindMedalKey(s)), isTrue, reason: s.id);
    }
    for (final key in ['gunluk', 'iletisim', 'gelecek', 'oyun', 'eglenceli']) {
      expect(_shipped(key), isTrue, reason: key);
    }
  });

  test('a row without a pack wears its kind', () {
    expect(konusMedalKey(_retired), 'eglenceli');
    expect(konusMedalKey(_warmUp), 'takdir_minnet');
    expect(konusKindMedalKey(_journey), 'gelecek');
    expect(konusKindMedalKey(_ladder), 'oyun');
  });

  testWidgets('a pack without its own medallion borrows one, not a hole', (
    tester,
  ) async {
    // "Yanımda" has no medal_yanimda.webp: it shares "Yemek"'s medallion.
    expect(topicMedal('yanimda').$1, topicMedal('yemek').$1);
    expect(_shipped('yanimda'), isTrue);
    await pumpScreen(
      tester,
      const Center(child: KonusMedal('yanimda', fallback: 'gelecek')),
    );
    await _loadImages(tester);
    expect(tester.takeException(), isNull);
    expect(_assetsShown(tester), [topicMedal('yanimda').$1]);
  });

  testWidgets('a medallion that is shipped shows itself', (tester) async {
    await pumpScreen(
      tester,
      const Center(child: KonusMedal('takdir_minnet', fallback: 'eglenceli')),
    );
    await _loadImages(tester);
    expect(tester.takeException(), isNull);
    expect(_assetsShown(tester), [topicMedal('takdir_minnet').$1]);
  });

  group('the line under a title says what happened, never who is awaited', () {
    late AppLocalizations l10n;
    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    });

    test('you answered, your partner has not', () {
      expect(konusPreview(l10n, _journey, 'Hilal'), 'Sen cevapladın');
    });

    test('your partner answered, you have not', () {
      expect(konusPreview(l10n, _retired, 'Hilal'), 'Hilal cevapladı');
    });

    test('the last thing said wins', () {
      expect(konusPreview(l10n, _warmUp, 'Hilal'), 'Sen: easy');
    });
  });

  testWidgets('Konuş: the title alone, and every real row with its medal', (
    tester,
  ) async {
    final repo = FakeDiscussionRepository()
      ..rows.addAll([_journey, _ladder, _warmUp, _retired]);
    final overrides = await PlayKit(discussion: repo).overrides();
    await pumpScreen(
      tester,
      ProviderScope(overrides: overrides, child: const DiscussScreen()),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _loadImages(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Konuş'), findsWidgets);
    expect(find.textContaining('hızınızda'), findsNothing);
    expect(find.textContaining('bekleniyor'), findsNothing);
    expect(find.byType(KonusMedal), findsNWidgets(4));
    expect(find.text('Mola zamanı'), findsOneWidget);
    expect(find.text('Hangimiz Daha...?'), findsOneWidget);
    expect(find.text('Sen: easy'), findsOneWidget);
    // Both "Yanımda" rows wear the medallion it shares; the others wear
    // their own (the retired family its kind's).
    final shown = _assetsShown(tester).toList();
    expect(shown.where((a) => a == topicMedal('yanimda').$1), hasLength(2));
    expect(shown, contains(topicMedal('takdir_minnet').$1));
    expect(shown, contains(topicMedal('eglenceli').$1));
  });
}
