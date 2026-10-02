import 'package:atcha/features/memories/domain/memory.dart';

import 'support/screens.dart';

/// A fuller story than the default three memories: three months of photos
/// and notes, by both of you.
ScreenWorld richGallery() {
  final w = ScreenWorld.couple();
  final rows =
      <
        (String, String, String, String, String?, String?, String, List<String>)
      >[
        // id, title, day, category, place, body, author, photo files
        (
          'g1',
          'Pazar kahvaltısı',
          '2026-10-11',
          'date',
          'Moda',
          null,
          Showcase.me,
          ['coffee.jpg'],
        ),
        (
          'g2',
          'Minnoş eve geldi',
          '2026-10-04',
          'home',
          null,
          'İlk gece yatağın altından çıkmadı.',
          Showcase.partnerId,
          ['cat.jpg', 'cat.jpg'],
        ),
        (
          'g3',
          'Uykusuz bir gece, uzun bir konuşma',
          '2026-10-02',
          'moment',
          null,
          'Sabaha karşı balkonda çay demledik; ileride nerede yaşamak istediğimizi ilk kez bu kadar açık konuştuk.',
          Showcase.me,
          [],
        ),
        (
          'g4',
          'Bozcaada’da gün batımı',
          '2026-09-21',
          'trip',
          'Bozcaada',
          null,
          Showcase.partnerId,
          ['sunset_sea.jpg', 'beach.jpg', 'stars.jpg'],
        ),
        (
          'g5',
          'Uludağ yolu',
          '2026-09-14',
          'trip',
          'Bursa',
          null,
          Showcase.me,
          ['mountains.jpg', 'mountains.jpg'],
        ),
        (
          'g6',
          'Konser çıkışı',
          '2026-09-02',
          'date',
          'Harbiye',
          null,
          Showcase.partnerId,
          ['city_lights.jpg'],
        ),
        (
          'g7',
          'Yıldızları saydık',
          '2026-08-15',
          'trip',
          'Datça',
          null,
          Showcase.partnerId,
          ['stars.jpg'],
        ),
        (
          'g8',
          'Annemle ilk akşam yemeği',
          '2026-08-09',
          'milestone',
          null,
          'Annem tatlıyı iki kez uzattı; bu iyiye işaret.',
          Showcase.partnerId,
          [],
        ),
        (
          'g9',
          'Plaj günü',
          '2026-08-03',
          'trip',
          'Kilyos',
          null,
          Showcase.me,
          ['beach.jpg'],
        ),
      ];
  for (final (id, title, day, category, place, body, by, files) in rows) {
    w.memories.memories[id] = Memory.fromJson({
      'id': id,
      'title': title,
      'body': body,
      'happened_on': day,
      'location_label': place,
      'category': category,
      'created_by': by,
      'memory_media': [
        for (final (i, f) in files.indexed)
          {
            'id': '$id-p$i',
            'storage_path': '${Showcase.coupleId}/$id/photo$i.jpg',
            'width': f == 'mountains.jpg' ? 900 : 1200,
            'height': f == 'mountains.jpg' ? 1200 : 900,
            'position': i,
          },
      ],
    });
    for (final (i, f) in files.indexed) {
      w.memories.photoFiles['${Showcase.coupleId}/$id/photo$i.jpg'] = f;
    }
  }
  return w;
}

/// Memories: the gallery, the editor (new, with photos, editing), the
/// detail page.
void main() {
  final kas = Routes.memory('m1');

  ScreenWorld withPicked() => ScreenWorld.couple()
    ..pickPhotos([
      'sunset_sea.jpg',
      'beach.jpg',
      'coffee.jpg',
      'city_lights.jpg',
    ]);

  Future<void> fillNew(ShotContext s) async {
    await s.tapLabel(s.t.memoryAddPhoto);
    await s.type('Kaş, ekim sonu.', field: find.byType(EditableText).first);
    await s.tapText(s.t.timelineMemoryTrip);
  }

  surface('memories', () {
    shot(
      'gallery',
      note: 'Three months of memories: a feature, a quilt, notes on paper.',
      world: richGallery,
      at: Routes.memories,
    );

    shot(
      'gallery_full',
      note: 'The whole gallery.',
      world: richGallery,
      at: Routes.memories,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'gallery_few',
      note: 'Three memories: Kaş, the new flat (a note), New Year.',
      world: ScreenWorld.couple,
      at: Routes.memories,
    );

    shot(
      'gallery_empty',
      note: 'No memories yet: the invitation.',
      world: () => ScreenWorld.couple()..memories.memories.clear(),
      at: Routes.memories,
    );

    shot(
      'gallery_loading',
      note: 'First load.',
      world: () => ScreenWorld.couple()..memories.gate = Completer<void>(),
      at: Routes.memories,
    );

    shot(
      'gallery_error',
      note: 'Could not load (offline).',
      world: () =>
          ScreenWorld.couple()..memories.listFailure = const OfflineFailure(),
      at: Routes.memories,
    );

    shot(
      'editor_new',
      note: 'A new memory, empty.',
      world: ScreenWorld.couple,
      at: Routes.newMemory,
    );

    shot(
      'editor_with_photos',
      note: 'Four photos picked, title typed, Trip chosen.',
      world: withPicked,
      at: Routes.newMemory,
      act: fillNew,
    );

    shot(
      'editor_with_photos_full',
      note: 'The editor with photos, whole page.',
      world: withPicked,
      at: Routes.newMemory,
      act: fillNew,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'editor_upload_failed',
      note: 'Saved, but one photo failed: retry on the tile.',
      world: () =>
          withPicked()..memories.failUploads.add(const OfflineFailure()),
      at: Routes.newMemory,
      act: (s) async {
        await fillNew(s);
        await s.tapText(s.t.memorySave);
      },
    );

    shot(
      'editor_edit',
      note: 'Editing the Kaş memory (six stored photos).',
      world: ScreenWorld.couple,
      at: Routes.editMemory('m1'),
    );

    shot(
      'detail',
      note: 'The Kaş memory: photos, story, place, who added it.',
      world: ScreenWorld.couple,
      at: kas,
    );

    shot(
      'detail_full',
      note: 'The Kaş memory, whole page.',
      world: ScreenWorld.couple,
      at: kas,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'detail_one_photo',
      note: 'New Year: one photo, no story.',
      world: ScreenWorld.couple,
      at: Routes.memory('m3'),
    );

    shot(
      'detail_few_photos',
      note: 'Bozcaada: three photos (one portrait print in the strip).',
      world: richGallery,
      at: Routes.memory('g4'),
    );

    shot(
      'gallery_opens_detail',
      note: 'Tapping the Bozcaada tile in the gallery opens its page.',
      world: richGallery,
      at: Routes.memories,
      act: (s) async {
        await s.scrollTo(find.text('Bozcaada’da gün batımı'));
        await s.tapText('Bozcaada’da gün batımı');
        expect(find.text(s.t.memoryOpenPhotos), findsNothing);
        expect(find.bySemanticsLabel(s.t.memoryOpenPhotos), findsOneWidget);
      },
    );

    shot(
      'viewer_first',
      note: 'Full screen: the first Kaş photo, counter and title in glass.',
      world: ScreenWorld.couple,
      at: Routes.photo('m1', 0),
    );

    shot(
      'viewer_middle',
      note: 'Full screen: photo 4 of 6 (a portrait).',
      world: ScreenWorld.couple,
      at: Routes.photo('m1', 4),
    );

    shot(
      'viewer_from_detail',
      note: 'Tapping the second print on the Kaş page opens it full screen.',
      world: ScreenWorld.couple,
      at: kas,
      act: (s) async {
        await s.scrollTo(find.text(s.t.memoryPhotosTitle), alignment: 0.5);
        await s.tapLabel(s.t.memoryPhotoOf(2));
        expect(find.text(s.t.memoryViewerCounter(2, 6)), findsOneWidget);
      },
    );

    shot(
      'detail_no_photos',
      note: 'A memory without photos.',
      world: ScreenWorld.couple,
      at: Routes.memory('m2'),
    );

    shot(
      'detail_delete_confirm',
      note: 'Deleting asks first.',
      world: ScreenWorld.couple,
      at: kas,
      act: (s) => s.tapLabel(s.t.memoryDeleteAction),
    );

    shot(
      'detail_photos_offline',
      note: 'Photos could not be signed (offline): placeholders.',
      world: () => ScreenWorld.couple()..memories.offline = true,
      at: kas,
    );

    shot(
      'detail_not_found',
      note: 'A link to a deleted memory.',
      world: ScreenWorld.couple,
      at: Routes.memory('m-gone'),
    );
  });
}
