import 'package:atcha/features/memories/domain/memory.dart';
import 'package:flutter/widgets.dart' show CustomScrollView, Offset, PageView;

import 'support/screens.dart';

/// Memories: the gallery (rich, few, empty, loading, error), the detail
/// page (photos, no photo, long story), the photo viewer, the editor (new,
/// with photos, uploading, failed upload, editing, discard, no permission).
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
    await s.scrollTo(find.text(s.t.memoryPhotosTitle), alignment: 0.05);
  }

  surface('memories', () {
    // ── Gallery ──────────────────────────────────────────────────────────
    shot(
      'gallery_rich',
      note:
          'Eleven memories over a year: the Kaş hero, then months as a '
          'mosaic; two without photos are paper cards.',
      world: _richGallery,
      at: Routes.memories,
    );

    shot(
      'gallery_rich_full',
      note: 'The rich gallery, whole page.',
      world: _richGallery,
      at: Routes.memories,
      fullPage: true,
      devices: {'iphone15', 'web_narrow', 'web_desktop'},
    );

    shot(
      'gallery_scrolled',
      note: 'Scrolled past the hero: the glass bar takes the title.',
      world: _richGallery,
      at: Routes.memories,
      act: (s) async {
        await s.tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -900),
        );
        await s.settle();
      },
    );

    shot(
      'gallery_few',
      note: 'The three showcase memories.',
      world: ScreenWorld.couple,
      at: Routes.memories,
    );

    shot(
      'gallery_no_photos',
      note: 'Memories without any photo: paper cards only, no hero.',
      world: () => ScreenWorld.couple()
        ..memories.memories.removeWhere((_, m) => m.photos.isNotEmpty)
        ..memories.put(_paper('n1', 'İlk “seni seviyorum”', '2026-08-14'))
        ..memories.put(_paper('n2', 'Anneannemle tanıştın', '2026-06-02')),
      at: Routes.memories,
    );

    shot(
      'gallery_empty',
      note: 'No memories yet: the art scene and one warm invitation.',
      world: () => ScreenWorld.couple()..memories.memories.clear(),
      at: Routes.memories,
    );

    shot(
      'gallery_loading',
      note: 'First load: skeleton hero and mosaic.',
      world: () => ScreenWorld.couple()..memories.gate = Completer<void>(),
      at: Routes.memories,
    );

    shot(
      'gallery_error',
      note: 'Could not load.',
      world: () =>
          ScreenWorld.couple()..memories.listFailure = const OfflineFailure(),
      at: Routes.memories,
    );

    // ── Detail ───────────────────────────────────────────────────────────
    shot(
      'detail',
      note: 'The Kaş memory: full-bleed photo, title, day, place, author.',
      world: ScreenWorld.couple,
      at: kas,
    );

    shot(
      'detail_full',
      note: 'The Kaş memory, whole page (story and photo strip).',
      world: ScreenWorld.couple,
      at: kas,
      fullPage: true,
      devices: {'iphone15', 'web_desktop'},
    );

    shot(
      'detail_scrolled',
      note: 'Reading: the photo has shrunk into a glass bar with the title.',
      world: ScreenWorld.couple,
      at: kas,
      act: (s) async {
        await s.tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -700),
        );
        await s.settle();
      },
    );

    shot(
      'detail_no_photos',
      note: 'A memory without photos: one sheet of paper.',
      world: ScreenWorld.couple,
      at: Routes.memory('m2'),
    );

    shot(
      'detail_long_text',
      note: 'A long story, whole page.',
      world: () => ScreenWorld.couple()..memories.put(_longStory()),
      at: Routes.memory('m-long'),
      fullPage: true,
      devices: {'iphone15', 'android_small'},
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

    // ── Viewer ───────────────────────────────────────────────────────────
    shot(
      'viewer_first',
      note: 'Full screen, photo 1 of 6.',
      world: ScreenWorld.couple,
      stack: [Routes.us, kas, Routes.photo('m1', 0)],
    );

    shot(
      'viewer_second',
      note: 'Swiped to photo 2 of 6.',
      world: ScreenWorld.couple,
      stack: [Routes.us, kas, Routes.photo('m1', 0)],
      act: (s) async {
        await s.tester.fling(
          find.byType(PageView),
          const Offset(-300, 0),
          1200,
        );
        await s.settle();
      },
    );

    shot(
      'viewer_portrait',
      note: 'A portrait photo (5 of 6), letterboxed on deep wine.',
      world: ScreenWorld.couple,
      stack: [Routes.us, kas, Routes.photo('m1', 4)],
    );

    // ── Editor ───────────────────────────────────────────────────────────
    shot(
      'editor_new',
      note: 'A new memory, empty: the camera invitation first.',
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
      'editor_uploading',
      note: 'Saving: photo 1 is up, photo 2 is uploading, 3 and 4 queued.',
      world: () => withPicked()
        ..memories.uploadGate = Completer<void>()
        ..memories.uploadGateAfter = 1,
      at: Routes.newMemory,
      act: (s) async {
        await fillNew(s);
        await s.tapText(s.t.memorySave, settle: false);
        await s.settle(max: const Duration(milliseconds: 900));
      },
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
      'editor_discard',
      note: 'Closing with unsaved changes asks first.',
      world: withPicked,
      at: Routes.newMemory,
      act: (s) async {
        await fillNew(s);
        await s.tapLabel(s.t.commonClose);
      },
    );

    shot(
      'editor_permission_denied',
      note: 'No photo permission: explained in place, with a retry.',
      world: () => ScreenWorld.couple()..picker.denied = true,
      at: Routes.newMemory,
      act: (s) => s.tapLabel(s.t.memoryAddPhoto),
    );
  });
}

Memory _paper(String id, String title, String day, {String? body}) =>
    Memory.fromJson({
      'id': id,
      'title': title,
      'body':
          body ??
          'Mutfakta, çay demlenirken. İkimiz de bir an sustuk, sonra güldük.',
      'happened_on': day,
      'category': 'milestone',
      'created_by': Showcase.me,
      'memory_media': const <Object?>[],
    });

Memory _photoMemory(
  ScreenWorld w,
  String id,
  String title,
  String day,
  String category,
  List<String> files, {
  String? place,
  bool mine = false,
}) {
  final media = <Map<String, Object?>>[];
  for (final (i, f) in files.indexed) {
    final path = '${Showcase.coupleId}/$id/p$i.jpg';
    w.memories.photoFiles[path] = f;
    final portrait = f == 'mountains.jpg';
    media.add({
      'id': '$id-p$i',
      'storage_path': path,
      'width': portrait ? 900 : 1200,
      'height': portrait ? 1200 : 900,
      'position': i,
    });
  }
  return Memory.fromJson({
    'id': id,
    'title': title,
    'happened_on': day,
    'location_label': place,
    'category': category,
    'created_by': mine ? Showcase.me : Showcase.partnerId,
    'memory_media': media,
  });
}

/// The showcase memories plus a year of others (photos reuse the fixture
/// images; two are paper cards).
ScreenWorld _richGallery() {
  final w = ScreenWorld.couple();
  for (final m in [
    _photoMemory(w, 'g1', 'Pazar kahvaltısı', '2026-10-05', 'moment', [
      'coffee.jpg',
    ], mine: true),
    _photoMemory(w, 'g2', 'Kapadokya’da balonlar', '2026-08-21', 'trip', [
      'mountains.jpg',
      'sunset_sea.jpg',
    ], place: 'Göreme'),
    _photoMemory(w, 'g3', 'Yıldızları saydığımız gece', '2026-08-09', 'date', [
      'stars.jpg',
    ], place: 'Datça'),
    _photoMemory(w, 'g4', 'Boncuk eve geldi', '2026-08-02', 'home', [
      'cat.jpg',
    ], mine: true),
    _photoMemory(w, 'g5', 'Kadıköy’de akşam', '2026-06-14', 'date', [
      'city_lights.jpg',
    ], place: 'Moda'),
    _photoMemory(w, 'g6', 'İlk tatilimiz', '2026-05-30', 'trip', [
      'beach.jpg',
      'sunset_sea.jpg',
    ], place: 'Bozcaada'),
    _photoMemory(w, 'g7', 'Bir yıl oldu', '2025-11-12', 'milestone', [
      'sunset_sea.jpg',
    ]),
  ]) {
    w.memories.put(m);
  }
  w.memories
    ..put(_paper('n1', 'İlk “seni seviyorum”', '2026-08-14'))
    ..put(
      _paper(
        'n2',
        'Anneannemle tanıştın',
        '2026-06-02',
        body: 'Sana üç tabak dolma yedirdi, sen hiç itiraz etmedin.',
      ),
    );
  return w;
}

Memory _longStory() => Memory.fromJson({
  'id': 'm-long',
  'title': 'Lizbon’da kaybolduğumuz gün',
  'body': [
    'Haritayı otelde unuttuk ve telefonların ikisinin de şarjı öğlene '
        'kadar bitti. Alfama’nın yokuşlarında bir saat dolandık, her köşede '
        '“bu sokağı gördük” dedik.',
    'Sonunda küçük bir pastanede oturduk. Kadın bize Portekizce bir şeyler '
        'anlattı, biz de anlamış gibi başımızı salladık. Pastel de nata '
        'hayatımızda yediğimiz en iyisiydi.',
    'Akşam tramvayla dönerken sen camdan şehri izliyordun. O an bir daha '
        'hiç kaybolmasak da olur ama bu günü hiç unutmayalım, diye '
        'düşündüm.',
  ].join('\n\n'),
  'happened_on': '2025-09-18',
  'location_label': 'Lizbon',
  'category': 'trip',
  'created_by': Showcase.me,
  'memory_media': const <Object?>[],
});
