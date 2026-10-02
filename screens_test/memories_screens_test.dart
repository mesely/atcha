import 'support/screens.dart';

/// Memories: the editor (new, with photos, editing), the detail page.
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
