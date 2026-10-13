import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/domain/memory_albums.dart';
import 'package:flutter_test/flutter_test.dart';

Memory m(String id, DateTime on, [MemoryCategory c = MemoryCategory.moment]) =>
    Memory(id: id, title: id, happenedOn: on, category: c, photos: const []);

void main() {
  final start = DateTime(2023, 5, 14);

  test('relationship years start on the day you got together', () {
    expect(relationshipYear(start, DateTime(2023, 5, 13)), isNull);
    expect(relationshipYear(start, DateTime(2023, 5, 14)), 1);
    expect(relationshipYear(start, DateTime(2024, 5, 13)), 1);
    expect(relationshipYear(start, DateTime(2024, 5, 14)), 2);
    expect(relationshipYear(start, DateTime(2026, 10, 13)), 4);
  });

  test('albums: years with memories first, then categories with memories', () {
    final memories = [
      m('a', DateTime(2023, 7, 1), MemoryCategory.trip),
      m('b', DateTime(2025, 1, 1), MemoryCategory.date),
      m('c', DateTime(2025, 6, 1)),
    ];
    final albums = albumsFor(memories, start);
    expect(albums.map((a) => a.key), [
      'year:1',
      'year:2',
      'year:3',
      'category:trip',
      'category:date',
      'category:moment',
    ]);
    expect(const MemoryAlbum.year(1).contains(memories[0], start), isTrue);
    expect(const MemoryAlbum.year(2).contains(memories[0], start), isFalse);
    expect(
      const MemoryAlbum.category(MemoryCategory.trip)
          .contains(memories[0], start),
      isTrue,
    );
  });

  test('no start date: only category albums', () {
    final albums = albumsFor([m('a', DateTime(2024))], null);
    expect(albums.map((a) => a.key), ['category:moment']);
  });

  test('albums are views: the memory itself is untouched', () {
    final memory = m('a', DateTime(2023, 7, 1), MemoryCategory.trip);
    albumsFor([memory], start);
    expect(memory.category, MemoryCategory.trip);
    expect(memory.happenedOn, DateTime(2023, 7, 1));
  });

  test('anniversary rewind lasts the anniversary week, then rests', () {
    expect(rewindYears(start, DateTime(2026, 5, 13)), isNull);
    expect(rewindYears(start, DateTime(2026, 5, 14)), 3);
    expect(rewindYears(start, DateTime(2026, 5, 20)), 3);
    expect(rewindYears(start, DateTime(2026, 5, 21)), isNull);
    expect(rewindYears(start, DateTime(2023, 5, 20)), isNull);
    expect(rewindYears(null, DateTime(2026, 5, 14)), isNull);
  });
}
