import 'dart:typed_data';

import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/features/celebration/celebration.dart';
import 'package:atcha/features/dates/data/important_dates_repository.dart';
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:atcha/features/dates/presentation/important_dates_screen.dart';
import 'package:atcha/features/discuss/data/discussion_repository.dart';
import 'package:atcha/features/memories/data/memory_repository.dart';
import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/domain/memory_streak.dart';
import 'package:atcha/features/memories/presentation/memories_screen.dart';
import 'package:atcha/features/memories/presentation/memory_detail_screen.dart';
import 'package:atcha/features/memories/presentation/memory_editor_screen.dart';
import 'package:atcha/features/memories/presentation/memory_suggestions.dart';
import 'package:atcha/features/memories/presentation/photo_viewer_screen.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_discussion_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_space_repositories.dart';
import '../../fakes/recording_analytics.dart';
import '../../helpers/golden.dart';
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

  /// The memory's conversation (comments and reactions) under the detail.
  final discussion = FakeDiscussionRepository();

  Future<Widget> wrap(Widget child, {List<Override> extra = const []}) async {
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
        discussionRepositoryProvider.overrideWithValue(discussion),
        analyticsProvider.overrideWithValue(analytics),
        clockProvider.overrideWithValue(() => DateTime(2026, 10, 2, 10)),
        ...extra,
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
        final memoriesBefore = kit.memories.memories.length;
        await pumpSpace(tester, kit, const MemoryEditorScreen());
        // Nothing to save yet: the button says a title is enough, and
        // nothing is sent.
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        await tester.pump();
        expect(find.text('Kaydetmek için bir başlık yeter.'), findsOneWidget);
        expect(kit.memories.memories, hasLength(memoriesBefore));

        await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
        await tester.pump();
        await tester.pump();
        expect(find.text('2/10'), findsOneWidget);

        await tester.enterText(
          find.byType(EditableText).first,
          '  Deniz kenarı  ',
        );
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
      'the first memory of the week: a small party, and the streak grows',
      (tester) async {
        Celebrations.enabled = true;
        addTearDown(() => Celebrations.enabled = false);
        final kit = SpaceKit();
        kit.memories.streak = MemoryStreak(
          weeks: 2,
          thisWeek: false,
          weekStart: DateTime(2026, 9, 28),
          recent: const [false, false, false, true, true, false],
        );
        await pumpSpace(tester, kit, const MemoryEditorScreen());
        await tester.enterText(find.byType(EditableText).first, 'Pazar');
        await tester.pump();
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.text('Bu hafta da bir anı biriktirdiniz'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('3 haftadır her hafta bir anı')),
          findsOneWidget,
          reason: 'the streak grew by this week',
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Bu hafta da bir anı biriktirdiniz'), findsNothing);

      },
    );

    testWidgets('a week that already has its memory: no second party', (
      tester,
    ) async {
      Celebrations.enabled = true;
      addTearDown(() => Celebrations.enabled = false);
      final kit = SpaceKit();
      await pumpSpace(tester, kit, const MemoryEditorScreen());
      await tester.enterText(find.byType(EditableText).first, 'Akşam');
      await tester.pump();
      await tester.ensureVisible(find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(kit.memories.created, hasLength(1));
      expect(find.textContaining('hafta'), findsNothing);
    });

    testWidgets('editing an old memory never throws the party', (tester) async {
      Celebrations.enabled = true;
      addTearDown(() => Celebrations.enabled = false);
      final kit = SpaceKit();
      kit.memories.streak = MemoryStreak(
        weeks: 2,
        thisWeek: false,
        weekStart: DateTime(2026, 9, 28),
      );
      await pumpSpace(tester, kit, const MemoryEditorScreen(memoryId: 'm-1'));
      await tester.enterText(find.byType(EditableText).first, 'Yeni başlık');
      await tester.pump();
      await tester.ensureVisible(find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.textContaining('hafta'), findsNothing);
    });

    testWidgets(
      'a save that lands before the next frame closes the editor without '
      'asking to discard',
      (tester) async {
        // The fakes answer in microtasks, so the save completes before a
        // `saving` frame is ever built: the pop meets the PopScope of the
        // last (dirty) build.
        final kit = SpaceKit()..picker.next = [photoBytes];
        await pumpSpace(
          tester,
          kit,
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    // The kit's ProviderScope sits under the app's
                    // navigator, so the pushed route borrows it.
                    builder: (_) => UncontrolledProviderScope(
                      container: ProviderScope.containerOf(context),
                      child: const MemoryEditorScreen(),
                    ),
                  ),
                ),
                child: const Text('open editor'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open editor'));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
        await tester.pump();
        await tester.pump();
        await tester.enterText(
          find.byType(EditableText).first,
          'Sahilde kahvaltı',
        );
        await tester.pump();
        await tester.ensureVisible(find.text('Kaydet'));
        await tester.tap(find.text('Kaydet'));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(kit.memories.created, hasLength(1));
        expect(find.text('Değişiklikler silinsin mi?'), findsNothing);
        expect(find.byType(MemoryEditorScreen), findsNothing);
        expect(find.text('open editor'), findsOneWidget);
        expect(find.text('Anı kaydedildi.'), findsOneWidget);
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
      expect(
        find.bySemanticsLabel('Fotoğraf ekle'),
        findsOneWidget,
        reason: 'still the empty photo well',
      );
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

  group('MemoriesScreen', () {
    testWidgets('the gallery shows the couple\'s memories as tiles by year', (
      tester,
    ) async {
      final kit = SpaceKit();
      kit.memories.memories['m-2'] = Memory(
        id: 'm-2',
        title: 'Balkonda çay',
        body: 'Sabaha kadar konuştuk.',
        happenedOn: DateTime(2024, 5, 2),
        category: MemoryCategory.moment,
        createdBy: TestSessions.me,
        photos: const [],
      );
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(find.text('Geçmiş'), findsOneWidget, reason: 'the page title');
      expect(find.text('Birlikte biriktirdikleriniz.'), findsNothing);
      expect(find.text('2024'), findsOneWidget, reason: 'the year header');
      // A plate speaks its title and day (the plate shows the date only).
      expect(
        find.bySemanticsLabel('İlk konserimiz, 14 Haziran 2024'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Balkonda çay, 2 Mayıs 2024'),
        findsOneWidget,
      );
      // The date plate: the day over the month.
      expect(find.text('14'), findsOneWidget, reason: 'the date plate');
      expect(find.text('Haz'), findsOneWidget);
      expect(find.text('İlk konserimiz'), findsOneWidget, reason: 'the title');
      expect(
        find.bySemanticsLabel('Anı ekle'),
        findsOneWidget,
        reason: 'one way to add: the card\'s button (no second plus)',
      );
      expect(
        find.byKey(const ValueKey('memories-prompt')),
        findsOneWidget,
        reason: 'the memory idea paper',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the memory idea is always there, with one add button; no '
        'close', (tester) async {
      final kit = SpaceKit();
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(find.byKey(const ValueKey('memories-prompt-add')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('memories-add')),
        findsNothing,
        reason: 'the card carries the add; no second plus at the top',
      );
      expect(
        find.bySemanticsLabel('3 haftadır her hafta bir anı'),
        findsOneWidget,
        reason: 'this week has one: the streak, said quietly',
      );
      expect(find.byKey(const ValueKey('memory-week-add')), findsNothing);
      expect(find.text('BU HAFTA'), findsOneWidget);
      expect(
        find.text(memorySuggestion('tr', DateTime(2026, 10, 2, 10))),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Kapat'), findsNothing);
    });

    testWidgets('an album narrows the archive; Hepsi brings it back', (
      tester,
    ) async {
      final kit = SpaceKit();
      // Albums appear once the archive is a real gallery.
      for (var i = 0; i < 11; i++) {
        kit.memories.memories['x-$i'] = Memory(
          id: 'x-$i',
          title: 'Gün $i',
          happenedOn: DateTime(2024, 6, 1 + i),
          category: MemoryCategory.moment,
          createdBy: TestSessions.me,
          photos: const [],
        );
      }
      await pumpSpace(
        tester,
        kit,
        const MemoriesScreen(),
        device: AtchaDevice.standard.withHeight(2600),
      );
      expect(find.text('Hepsi'), findsOneWidget);
      final plate = find.byKey(
        const ValueKey('plate-x-3'),
        skipOffstage: false,
      );
      expect(plate, findsOneWidget);
      await tester.tap(find.text('Buluşmalarımız · 1'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey('plate-m-1'), skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('plate-x-3'), skipOffstage: false),
        findsNothing,
        reason: 'the everyday memories leave the Dates album',
      );
      await tester.tap(find.text('Hepsi'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey('plate-x-3'), skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('no memories: the invitation to add the first one', (
      tester,
    ) async {
      final kit = SpaceKit()..memories.memories.clear();
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(
        find.text('İlk anınızı birlikte saklamak ister misiniz?', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('İlk anıyı ekle'), findsOneWidget);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      final kit = SpaceKit()..memories.listFailure = const OfflineFailure();
      await pumpSpace(tester, kit, const MemoriesScreen());
      expect(find.text('Anılar yüklenemedi.'), findsOneWidget);
      kit.memories.listFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byKey(const ValueKey('plate-m-1')), findsOneWidget);
    });
  });

  group('MemoryDetailScreen', () {
    testWidgets('a partner edit keeps the creator and adds the editor', (
      tester,
    ) async {
      final kit = SpaceKit();
      final m = kit.memories.memories['m-1']!;
      kit.memories.memories['m-1'] = Memory(
        id: m.id,
        title: m.title,
        body: m.body,
        happenedOn: m.happenedOn,
        locationLabel: m.locationLabel,
        category: m.category,
        createdBy: TestSessions.partnerId,
        editedBy: TestSessions.me,
        photos: m.photos,
      );
      await pumpSpace(tester, kit, const MemoryDetailScreen(memoryId: 'm-1'));
      expect(find.text('Hilal ekledi · Selman düzenledi'), findsOneWidget);
    });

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

  group('PhotoViewerScreen', () {
    testWidgets('opens at the tapped photo and swipes through the set', (
      tester,
    ) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const PhotoViewerScreen(memoryId: 'm-1', index: 1),
      );
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.text('İlk konserimiz'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('3 / 3'), findsOneWidget);
    });

    testWidgets('a memory that is gone reads as gone', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const PhotoViewerScreen(memoryId: 'not-mine', index: 0),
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
        // The distance and the year share one quiet line of the row.
        expect(find.textContaining('7 ay sonra'), findsOneWidget);
        // First date (2 March): later, its fourth year.
        expect(find.textContaining('5 ay sonra'), findsOneWidget);
        // The first date's fourth year, and the couple's (2023 → 2027).
        expect(find.textContaining('4. yıl'), findsNWidgets(2));
        await tester.scrollUntilVisible(
          find.textContaining('Geçti'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('Geçti'), findsOneWidget);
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
    testWidgets('important dates', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const ImportantDatesScreen(),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await settleImages(tester, finishArtFade: true);
      await golden('important_dates');
    }, tags: 'golden');

    testWidgets('important date sheet', (tester) async {
      await pumpSpace(
        tester,
        SpaceKit(),
        const ImportantDatesScreen(),
        forGolden: true,
      );
      await tester.tap(find.text('Gün ekle'));
      await tester.pumpAndSettle();
      await settleImages(tester, finishArtFade: true);
      await golden('important_date_sheet');
    }, tags: 'golden');
  });
}
