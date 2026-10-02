import 'dart:typed_data';

import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/features/dates/data/important_dates_repository.dart';
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:atcha/features/dates/presentation/important_dates_screen.dart';
import 'package:atcha/features/memories/data/memory_repository.dart';
import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/presentation/memories_screen.dart';
import 'package:atcha/features/memories/presentation/memory_detail_screen.dart';
import 'package:atcha/features/memories/presentation/memory_editor_screen.dart';
import 'package:atcha/features/memories/presentation/photo_viewer_screen.dart';
import 'package:atcha/features/memories/presentation/widgets/memory_mosaic.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_space_repositories.dart';
import '../../fakes/recording_analytics.dart';
import '../../helpers/pump.dart';

class SpaceKit {
  final memories = FakeMemoryRepository({
    'm-1': Memory(
      id: 'm-1',
      title: 'İlk konserimiz',
      body: 'Yağmur yağıyordu, şemsiyemiz yoktu ve hiç umursamadık.',
      happenedOn: DateTime(2024, 6, 14),
      locationLabel: 'Harbiye Açıkhava',
      category: MemoryCategory.date,
      createdBy: TestSessions.partnerId,
      photos: const [
        MemoryPhoto(
          id: 'p1',
          storagePath: 'c-1/m-1/aaaaaaaa.jpg',
          width: 1600,
          height: 1200,
        ),
        MemoryPhoto(id: 'p2', storagePath: 'c-1/m-1/bbbbbbbb.jpg', position: 1),
        MemoryPhoto(id: 'p3', storagePath: 'c-1/m-1/cccccccc.jpg', position: 2),
      ],
    ),
  });
  final picker = FakePhotoPicker();
  final processor = FakePhotoProcessor();
  final dates = FakeImportantDatesRepository([
    ImportantDate(
      id: 'd1',
      title: 'Hilal doğum günü',
      date: DateTime(1997, 10, 20),
      kind: DateKind.birthday,
    ),
    ImportantDate(
      id: 'd2',
      title: 'İlk buluşma',
      date: DateTime(2023, 3, 2),
      kind: DateKind.anniversary,
    ),
    ImportantDate(
      id: 'd3',
      title: 'Taşınma günü',
      date: DateTime(2026, 8),
      recurring: false,
    ),
  ]);
  final analytics = RecordingAnalytics();

  Future<Widget> wrap(Widget child) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionRepositoryProvider.overrideWithValue(
          FakeSessionRepository(TestSessions.connected()),
        ),
        memoryRepositoryProvider.overrideWithValue(memories),
        photoPickerProvider.overrideWithValue(picker),
        photoProcessorProvider.overrideWithValue(processor),
        importantDatesRepositoryProvider.overrideWithValue(dates),
        analyticsProvider.overrideWithValue(analytics),
        clockProvider.overrideWithValue(() => DateTime(2026, 10, 2, 10)),
      ],
      child: child,
    );
  }
}

Future<void> pumpSpace(
  WidgetTester tester,
  SpaceKit kit,
  Widget child, {
  AtchaDevice device = AtchaDevice.standard,
  Brightness brightness = Brightness.light,
  bool forGolden = false,
}) async {
  await pumpScreen(
    tester,
    await kit.wrap(child),
    device: device,
    brightness: brightness,
    forGolden: forGolden,
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> golden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
).whenComplete(() => debugDisableShadows = true);

void main() {
  final photoBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);

  group('MemoryEditorScreen', () {
    testWidgets(
      'saving needs a title; a new memory is created in the couple with its photos',
      (tester) async {
        final kit = SpaceKit()..picker.next = [photoBytes, photoBytes];
        await pumpSpace(tester, kit, const MemoryEditorScreen());
        final save = find.widgetWithText(AnimatedContainer, 'Kaydet');
        expect(tester.widget<AnimatedContainer>(save.first), isNotNull);

        await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
        await tester.pump();
        await tester.pump();
        expect(find.text('2/10'), findsOneWidget);

        await tester.enterText(
          find.byType(EditableText).first,
          '  Deniz kenarı  ',
        );
        await tester.pump();
        await tester.ensureVisible(find.text('Seyahat'));
        await tester.pump();
        await tester.tap(find.text('Seyahat'));
        await tester.pump();
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(kit.memories.created.single.$1, 'c-1');
        expect(kit.memories.created.single.$2.toRow()['title'], 'Deniz kenarı');
        expect(kit.memories.created.single.$2.category, MemoryCategory.trip);
        expect(kit.memories.uploads.map((u) => u.$2), [0, 1]);
        expect(kit.analytics.names, contains(AnalyticsEvent.memoryCreated));
      },
    );

    testWidgets(
      'a failed photo stays with a retry while the memory itself is saved',
      (tester) async {
        final kit = SpaceKit()
          ..picker.next = [photoBytes]
          ..memories.failUploads.add(const OfflineFailure());
        await pumpSpace(tester, kit, const MemoryEditorScreen());
        await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
        await tester.pump();
        await tester.pump();
        await tester.enterText(find.byType(EditableText).first, 'Kahvaltı');
        await tester.pump();
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(kit.memories.created, hasLength(1));
        expect(
          find.text('Anı kaydedildi; 1 fotoğraf yüklenemedi.'),
          findsOneWidget,
        );
        expect(find.text('Bitti'), findsOneWidget);

        await tester.tap(find.text('Tekrar dene').last);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(kit.memories.uploads, hasLength(2), reason: 'retried once');
        expect(
          kit.memories.created,
          hasLength(1),
          reason: 'the memory is not created twice',
        );
      },
    );

    testWidgets('no photo permission is explained, nothing crashes', (
      tester,
    ) async {
      final kit = SpaceKit()..picker.denied = true;
      await pumpSpace(tester, kit, const MemoryEditorScreen());
      await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
      await tester.pump();
      await tester.pump();
      expect(
        find.textContaining('Fotoğraflarına erişim izni yok'),
        findsOneWidget,
      );
    });

    testWidgets('an unreadable photo is refused with a reason', (tester) async {
      final kit = SpaceKit()
        ..picker.next = [photoBytes]
        ..processor.problem = PhotoProblem.unreadable;
      await pumpSpace(tester, kit, const MemoryEditorScreen());
      await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Bu fotoğraf açılamadı. Başka bir tane dene.'),
        findsOneWidget,
      );
      expect(find.text('0/10'), findsOneWidget);
    });

    testWidgets(
      'editing: removed photos are deleted on save, the text is updated',
      (tester) async {
        final kit = SpaceKit();
        await pumpSpace(tester, kit, const MemoryEditorScreen(memoryId: 'm-1'));
        expect(find.text('3/10'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Fotoğrafı kaldır').first);
        await tester.pump();
        await tester.enterText(
          find.byType(EditableText).first,
          'İlk konserimiz (yağmurlu)',
        );
        await tester.pump();
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(kit.memories.removedPhotos, ['p1']);
        expect(
          kit.memories.updated.single.$2.title,
          'İlk konserimiz (yağmurlu)',
        );
      },
    );
  });

  group('MemoryDetailScreen', () {
    testWidgets('shows the memory and asks before deleting it', (tester) async {
      final kit = SpaceKit();
      await pumpSpace(tester, kit, const MemoryDetailScreen(memoryId: 'm-1'));
      expect(find.text('İlk konserimiz'), findsOneWidget);
      expect(find.text('Hilal ekledi'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Sil'));
      await tester.pumpAndSettle();
      expect(find.text('Bu anı silinsin mi?'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(kit.memories.deleted, isEmpty);
      await tester.tap(find.bySemanticsLabel('Sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anıyı sil'));
      await tester.pump();
      await tester.pump();
      expect(kit.memories.deleted, ['m-1']);
    });

    testWidgets('a memory of another couple (or gone) reads as gone', (
      tester,
    ) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const MemoryDetailScreen(memoryId: 'not-mine'),
      );
      expect(find.text('Bu anı artık yok.'), findsOneWidget);
    });
  });

  group('ImportantDates', () {
    test('next occurrence, distances, ordering', () {
      final today = DateTime(2026, 10, 2);
      expect(
        nextOccurrenceOf(DateTime(1997, 10, 20), today, recurring: true),
        DateTime(2026, 10, 20),
      );
      expect(
        nextOccurrenceOf(DateTime(2023, 3, 2), today, recurring: true),
        DateTime(2027, 3, 2),
      );
      expect(
        nextOccurrenceOf(
          DateTime(2020, 2, 29),
          DateTime(2027),
          recurring: true,
        ),
        DateTime(2027, 2, 28),
      );
      expect(
        nextOccurrenceOf(DateTime(2026, 8), today, recurring: false),
        isNull,
      );
      expect(Distance.of(0), isA<DistanceToday>());
      expect(
        Distance.of(18),
        isA<DistanceWeeks>().having((d) => d.count, 'count', 3),
      );
      expect(
        Distance.of(150),
        isA<DistanceMonths>().having((d) => d.count, 'count', 5),
      );
      final sorted = sortByNext(SpaceKit().dates.dates, today);
      expect(sorted.map((d) => d.id), ['d1', 'd2', 'd3']);
    });

    testWidgets(
      'the next day counts down; the rest show horizon distances; adding a '
      'date goes through the sheet',
      (tester) async {
        final kit = SpaceKit();
        await pumpSpace(tester, kit, const ImportantDatesScreen());
        // The hero: Hilal's birthday in 18 days.
        expect(find.text('Hilal doğum günü'), findsOneWidget);
        expect(find.text('18'), findsOneWidget);
        expect(find.text('gün kaldı'), findsOneWidget);
        // The relationship anniversary (14 May) on its own row.
        expect(find.text('Yıldönümünüz'), findsOneWidget);
        expect(find.text('7 ay sonra'), findsOneWidget);
        // First date (2 March): later, its fourth year.
        expect(find.text('5 ay sonra'), findsOneWidget);
        // The first date's fourth year, and the couple's (2023 → 2027).
        expect(find.textContaining('4. yıl'), findsNWidgets(2));
        await tester.ensureVisible(find.text('Geçti'));
        expect(find.text('Geçti'), findsOneWidget);
        await tester.tap(find.text('Gün ekle'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText).last, 'Nişan');
        await tester.pump();
        await tester.tap(find.text('Kaydet'));
        await tester.pumpAndSettle();
        expect(kit.dates.created.single.title, 'Nişan');
        expect(find.text('Nişan'), findsOneWidget);
      },
    );
  });

  group('MemoryEditorScreen leaving', () {
    Future<void> pushEditor(WidgetTester tester, SpaceKit kit) async {
      await pumpSpace(
        tester,
        kit,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MemoryEditorScreen(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni anı'), findsOneWidget);
    }

    testWidgets(
      'a save that finishes within one frame closes the editor with the '
      'toast only, never the discard dialog',
      (tester) async {
        final kit = SpaceKit();
        await pushEditor(tester, kit);
        await tester.enterText(find.byType(EditableText).first, 'Kahvaltı');
        await tester.pump();
        // The fakes answer within the same frame: no `saving` frame is
        // ever built before the editor pops.
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(kit.memories.created, hasLength(1));
        expect(find.text('Değişiklikler silinsin mi?'), findsNothing);
        expect(find.text('Yeni anı'), findsNothing, reason: 'editor closed');
        expect(find.text('Anı kaydedildi.'), findsOneWidget);
        expect(find.text('open'), findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
      },
    );

    testWidgets('closing with unsaved changes still asks first', (
      tester,
    ) async {
      final kit = SpaceKit();
      await pushEditor(tester, kit);
      await tester.enterText(find.byType(EditableText).first, 'Yarım');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text('Değişiklikler silinsin mi?'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni anı'), findsOneWidget, reason: 'stayed');
      await tester.tap(find.bySemanticsLabel('Kapat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Değişiklikleri sil'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni anı'), findsNothing);
      expect(kit.memories.created, isEmpty);
    });

    testWidgets('an untouched editor closes without asking', (tester) async {
      final kit = SpaceKit();
      await pushEditor(tester, kit);
      await tester.tap(find.bySemanticsLabel('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text('Değişiklikler silinsin mi?'), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('Memories gallery', () {
    Memory memory(String id, String title, DateTime day, {int photos = 0}) =>
        Memory(
          id: id,
          title: title,
          happenedOn: day,
          category: MemoryCategory.moment,
          createdBy: TestSessions.partnerId,
          photos: [
            for (var i = 0; i < photos; i++)
              MemoryPhoto(
                id: '$id-$i',
                storagePath: 'c-1/$id/$i.jpg',
                position: i,
              ),
          ],
        );

    test('chapters group by month and never leave a lone tile', () {
      final chapters = memoryChapters([
        memory('a', 'A', DateTime(2026, 10, 5)),
        memory('b', 'B', DateTime(2026, 9, 7)),
        memory('c', 'C', DateTime(2026, 8, 21)),
        memory('d', 'D', DateTime(2026, 8, 2)),
        memory('e', 'E', DateTime(2026, 6, 14)),
        memory('f', 'F', DateTime(2026, 6, 2)),
        memory('g', 'G', DateTime(2026, 5, 30)),
        memory('h', 'H', DateTime(2025, 11, 12)),
      ]);
      expect(
        [for (final c in chapters) c.memories.map((m) => m.id).join()],
        ['abcd', 'efgh'],
      );
      expect(chapters.first.newest, DateTime(2026, 10));
      expect(chapters.first.oldest, DateTime(2026, 8));
      expect(chapters.last.oldest, DateTime(2025, 11));
    });

    test('the mosaic plan uses every tile, in rhythm, wider on desktop', () {
      for (final width in [342.0, 600.0, 1100.0]) {
        for (var n = 1; n <= 13; n++) {
          final plan = planMosaic(n, width);
          expect(plan.fold(0, (sum, s) => sum + s.count), n);
        }
      }
      expect(planMosaic(9, 342), [
        MosaicShape.featureStart,
        MosaicShape.pair,
        MosaicShape.featureEnd,
        MosaicShape.wide,
      ]);
      expect(planMosaic(7, 1100), [MosaicShape.featureStart, MosaicShape.quad]);
      expect(
        planMosaic(6, 342).toSet(),
        isNot(equals({MosaicShape.pair})),
        reason: 'never a grid of identical tiles',
      );
    });

    testWidgets('the latest photo memory leads; the rest follow as tiles', (
      tester,
    ) async {
      final kit = SpaceKit();
      kit.memories.memories
        ..['m-2'] = memory('m-2', 'Ev partisi', DateTime(2024, 5, 2))
        ..['m-3'] = memory('m-3', 'Sahilde', DateTime(2024, 4, 9), photos: 2);
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(tester.takeException(), isNull);
      // The hero: the most recent memory with photos.
      expect(find.text('İlk konserimiz'), findsOneWidget);
      expect(find.text('Son anınız'), findsOneWidget);
      expect(find.text('3 anı  ·  5 fotoğraf'), findsOneWidget);
      // A paper card and a photo tile, under one chapter header.
      expect(find.text('Mayıs – Nisan 2024'), findsOneWidget);
      expect(find.text('Ev partisi'), findsOneWidget);
      expect(find.text('Sahilde'), findsOneWidget);
      expect(find.bySemanticsLabel('Anı ekle'), findsOneWidget);
    });

    testWidgets('no memories: the art and one invitation', (tester) async {
      final kit = SpaceKit()..memories.memories.clear();
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(find.text('İlk anınızı birlikte saklayın'), findsOneWidget);
      expect(find.text('İlk anıyı ekle'), findsOneWidget);
      expect(find.bySemanticsLabel('Anı ekle'), findsNothing);
    });

    testWidgets('a failed load says so and retries', (tester) async {
      final kit = SpaceKit()..memories.listFailure = const OfflineFailure();
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(find.text('Anılar yüklenemedi.'), findsOneWidget);
      kit.memories.listFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('İlk konserimiz'), findsOneWidget);
    });
  });

  group('PhotoViewerScreen', () {
    testWidgets('pages through the photos with a counter and a close', (
      tester,
    ) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const PhotoViewerScreen(memoryId: 'm-1', index: 1),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Fotoğraf 2 / 3'), findsWidgets);
      expect(find.bySemanticsLabel('Kapat'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
    });
  });

  group('Important dates plan', () {
    final today = DateTime(2026, 10, 24);
    ImportantDate date(
      String id,
      DateTime day, {
      DateKind kind = DateKind.custom,
      bool recurring = true,
    }) => ImportantDate(
      id: id,
      title: id,
      date: day,
      kind: kind,
      recurring: recurring,
    );

    test('the soonest day leads; this month, later and passed follow', () {
      final plan = planImportantDates(
        [
          date('later', DateTime(1990, 3, 8), kind: DateKind.birthday),
          date('month', DateTime(2026, 10, 30), recurring: false),
          date('next', DateTime(1996, 10, 26), kind: DateKind.birthday),
          date('passed', DateTime(2026, 9, 12), recurring: false),
          date('first', DateTime(2023, 11), kind: DateKind.anniversary),
        ],
        today,
        relationshipStart: DateTime(2023, 11, 12),
        anniversaryTitle: 'Yıldönümünüz',
      );
      expect(plan.hero!.title, 'next');
      expect(plan.hero!.days, 2);
      expect(plan.thisMonth.map((u) => u.title), ['month']);
      expect(plan.later.map((u) => u.title), ['first', 'later']);
      expect(plan.later.first.years, 3);
      expect(plan.later.last.years, isNull, reason: 'no ages for birthdays');
      expect(plan.past.map((d) => d.id), ['passed']);
      expect(plan.anniversary!.title, 'Yıldönümünüz');
      expect(plan.anniversary!.days, 19);
      expect(plan.anniversary!.years, 3);
    });

    test('the anniversary takes the hero when it is next, today counts 0', () {
      final plan = planImportantDates(
        [date('later', DateTime(1990, 3, 8))],
        DateTime(2026, 11, 12, 18),
        relationshipStart: DateTime(2023, 11, 12),
      );
      expect(plan.hero!.isRelationship, isTrue);
      expect(plan.hero!.days, 0);
      expect(plan.anniversary, isNull);
      expect(plan.later.map((u) => u.title), ['later']);
    });

    test('29 February falls on 28 February in other years; empty is empty', () {
      final plan = planImportantDates([
        date('leap', DateTime(2020, 2, 29)),
      ], DateTime(2027, 2));
      expect(plan.hero!.next, DateTime(2027, 2, 28));
      expect(plan.hero!.days, 27);
      final none = planImportantDates(const [], today);
      expect(none.hero, isNull);
      expect(none.anniversary, isNull);
    });
  });

  group('renders', () {
    testWidgets('editor, new', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const MemoryEditorScreen(),
        device: AtchaDevice.standard.withHeight(1400),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('memory_editor_new');
    });

    testWidgets('editor, existing with photos', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const MemoryEditorScreen(memoryId: 'm-1'),
        device: AtchaDevice.standard.withHeight(1400),
        forGolden: true,
      );
      await golden('memory_editor_edit');
    });

    testWidgets('detail', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const MemoryDetailScreen(memoryId: 'm-1'),
        device: AtchaDevice.standard.withHeight(1200),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('memory_detail');
    });

    testWidgets('detail dark', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const MemoryDetailScreen(memoryId: 'm-1'),
        brightness: Brightness.dark,
        forGolden: true,
      );
      await golden('memory_detail_dark');
    });

    testWidgets('important dates', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const ImportantDatesScreen(),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('important_dates');
    });

    testWidgets('important date sheet', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const ImportantDatesScreen(),
        forGolden: true,
      );
      await tester.tap(find.text('Gün ekle'));
      await tester.pumpAndSettle();
      await golden('important_date_sheet');
    });
  });
}
