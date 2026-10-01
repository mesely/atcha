import 'package:atcha/features/us/domain/calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('daysBetween', () {
    test('counts calendar days, ignoring time of day', () {
      expect(
        daysBetween(DateTime(2026, 10, 1, 23, 59), DateTime(2026, 10, 2)),
        1,
      );
      expect(daysBetween(DateTime(2026, 10, 2), DateTime(2026, 10, 1, 23)), -1);
      expect(daysBetween(DateTime(2026, 10), DateTime(2026, 10, 1, 18)), 0);
    });

    test('is the same for local and UTC values of the same date', () {
      final local = daysBetween(DateTime(2023, 11, 12), DateTime(2026, 10, 24));
      final utc = daysBetween(
        DateTime.utc(2023, 11, 12),
        DateTime.utc(2026, 10, 24, 23, 30),
      );
      final mixed = daysBetween(
        DateTime.utc(2023, 11, 12, 21),
        DateTime(2026, 10, 24, 1),
      );
      expect(local, 1077);
      expect(utc, local);
      expect(mixed, local);
    });

    test('is unaffected by daylight-saving transitions', () {
      // Europe and the US change clocks in late March and late October.
      expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
      expect(daysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
      expect(daysBetween(DateTime(2026), DateTime(2027)), 365);
    });

    test('counts leap days', () {
      expect(daysBetween(DateTime(2028), DateTime(2029)), 366);
      expect(daysBetween(DateTime(2028, 2, 28), DateTime(2028, 3)), 2);
      expect(daysBetween(DateTime(2027, 2, 28), DateTime(2027, 3)), 1);
    });
  });

  test('addDays rolls over months and years', () {
    expect(addDays(DateTime(2026, 12, 30), 3), DateTime.utc(2027, 1, 2));
    expect(addDays(DateTime(2028, 2, 28), 1), DateTime.utc(2028, 2, 29));
    expect(addDays(DateTime(2026, 3), -1), DateTime.utc(2026, 2, 28));
    expect(
      addDays(DateTime.utc(2023, 11, 12, 22), 999),
      DateTime.utc(2026, 8, 7),
    );
  });

  test('isLeapYear follows the Gregorian rules', () {
    expect(isLeapYear(2024), isTrue);
    expect(isLeapYear(2026), isFalse);
    expect(isLeapYear(1900), isFalse);
    expect(isLeapYear(2000), isTrue);
  });

  group('anniversary', () {
    test('is the same month and day', () {
      expect(
        anniversary(DateTime(2023, 11, 12), 3),
        DateTime.utc(2026, 11, 12),
      );
    });

    test('29 February falls on 28 February in common years', () {
      final start = DateTime(2024, 2, 29);
      expect(anniversary(start, 1), DateTime.utc(2025, 2, 28));
      expect(anniversary(start, 4), DateTime.utc(2028, 2, 29));
    });

    test('works backwards', () {
      expect(anniversary(DateTime(2028, 2, 29), -1), DateTime.utc(2027, 2, 28));
      expect(
        anniversary(DateTime(2026, 10, 24), -1),
        DateTime.utc(2025, 10, 24),
      );
    });
  });

  test('monthOf and isSameDay', () {
    expect(monthOf(DateTime(2026, 10, 24, 13)), DateTime.utc(2026, 10));
    expect(
      isSameDay(DateTime(2026, 10, 24, 1), DateTime.utc(2026, 10, 24, 23)),
      isTrue,
    );
    expect(isSameDay(DateTime(2026, 10, 24), DateTime(2026, 10, 25)), isFalse);
  });
}
