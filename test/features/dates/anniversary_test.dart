// The couple's anniversary is derived from the shared relationship_start
// and appears wherever upcoming days do (regression: Biz's "Yaklaşan" shelf
// only listed stored dates, so the anniversary never showed there).
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 10, 5);
  final birthday = ImportantDate(
    id: '6d7f0c9e-1d2b-4f3a-9a1e-0c1d2e3f4a5b',
    title: 'Hilal doğum günü',
    date: DateTime(1999, 11, 2),
    kind: DateKind.birthday,
  );

  test('no start date: no made-up anniversary', () {
    final days = upcomingWithAnniversary([birthday], today);
    expect(days.map((d) => d.id), [birthday.id]);
  });

  test('the shared start date adds one yearly anniversary beside the '
      'stored dates, soonest first', () {
    final days = upcomingWithAnniversary(
      [birthday],
      today,
      relationshipStart: DateTime(2026, 5, 31),
    );
    expect(days.map((d) => d.id), [birthday.id, ImportantDate.relationshipId]);
    final anniversary = days.last;
    expect(anniversary.isRelationship, isTrue);
    expect(anniversary.kind, DateKind.anniversary);
    expect(anniversary.recurring, isTrue);
    expect(anniversary.nextOccurrence(today), DateTime(2027, 5, 31));
  });

  test('exactly one anniversary, whatever the stored list holds', () {
    final days = upcomingWithAnniversary(
      [birthday, ImportantDate.relationship(DateTime(2020, 3, 14))],
      today,
      relationshipStart: DateTime(2026, 5, 31),
    );
    expect(days.where((d) => d.isRelationship), hasLength(1));
    expect(
      days.firstWhere((d) => d.isRelationship).date,
      DateTime(2026, 5, 31),
    );
  });

  test('date only: a start at any hour is that calendar day', () {
    final d = ImportantDate.relationship(DateTime(2026, 5, 31, 23, 59));
    expect(d.date, DateTime(2026, 5, 31));
    expect(
      d.nextOccurrence(DateTime(2027, 5, 31, 0, 1)),
      DateTime(2027, 5, 31),
    );
  });

  test('a changed start date moves the anniversary with it', () {
    final days = upcomingWithAnniversary(
      const [],
      today,
      relationshipStart: DateTime(2024, 10, 20),
    );
    expect(days.single.nextOccurrence(today), DateTime(2026, 10, 20));
  });

  test('started today: the first anniversary is a year away, not today', () {
    final d = ImportantDate.relationship(today);
    expect(d.nextOccurrence(today), DateTime(2027, 10, 5));
    final days = upcomingWithAnniversary(
      const [],
      today,
      relationshipStart: today,
    );
    expect(days.single.nextOccurrence(today), DateTime(2027, 10, 5));
  });
}
