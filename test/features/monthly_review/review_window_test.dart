import 'package:atcha/features/monthly_review/domain/review_window.dart';
import 'package:flutter_test/flutter_test.dart';

/// A Turkish civil date as the UTC instant it happens at (UTC+3).
DateTime tr(int y, int m, int d, [int h = 12, int min = 0]) =>
    DateTime.utc(y, m, d, h - 3, min);

void main() {
  group('last five days', () {
    test('a 31-day month opens on the 27th', () {
      expect(ReviewWindow.of(tr(2026, 10, 26)).isNone, isTrue);
      final w = ReviewWindow.of(tr(2026, 10, 27));
      expect(w.isOpen, isTrue);
      expect(w.daysLeft, 5);
      expect(w.monthKey, '2026-10');
      expect(ReviewWindow.of(tr(2026, 10, 31)).daysLeft, 1);
    });

    test('30-day month opens on the 26th', () {
      expect(ReviewWindow.of(tr(2026, 11, 25)).isNone, isTrue);
      expect(ReviewWindow.of(tr(2026, 11, 26)).isOpen, isTrue);
      expect(ReviewWindow.of(tr(2026, 11, 30)).daysLeft, 1);
    });

    test('February: 28 and 29 days', () {
      expect(ReviewWindow.of(tr(2027, 2, 23)).isNone, isTrue);
      expect(ReviewWindow.of(tr(2027, 2, 24)).isOpen, isTrue); // 24..28
      expect(ReviewWindow.of(tr(2028, 2, 24)).isNone, isTrue); // leap year
      expect(ReviewWindow.of(tr(2028, 2, 25)).isOpen, isTrue); // 25..29
      expect(ReviewWindow.of(tr(2028, 2, 29)).daysLeft, 1);
    });
  });

  group('the quiet tail', () {
    test('the first two days of the next month, never promoted', () {
      final first = ReviewWindow.of(tr(2026, 11, 1));
      expect(first.isGrace, isTrue);
      expect(first.monthKey, '2026-10');
      expect(first.daysLeft, 2);
      expect(ReviewWindow.of(tr(2026, 11, 2)).daysLeft, 1);
      expect(ReviewWindow.of(tr(2026, 11, 3)).isNone, isTrue);
    });

    test('the year changes: December reviewed on 1 January', () {
      final w = ReviewWindow.of(tr(2027, 1, 1));
      expect(w.isGrace, isTrue);
      expect(w.monthKey, '2026-12');
      expect(ReviewWindow.of(tr(2026, 12, 27)).isOpen, isTrue);
    });
  });

  group('Europe/Istanbul', () {
    test('23:30 UTC on the 26th is already the 27th in Turkey', () {
      final w = ReviewWindow.of(DateTime.utc(2026, 10, 26, 21, 30));
      expect(w.isOpen, isTrue);
    });

    test('21:01 UTC on the 31st is already 1 November in Turkey', () {
      final w = ReviewWindow.of(DateTime.utc(2026, 10, 31, 21, 1));
      expect(w.isGrace, isTrue);
      expect(w.monthKey, '2026-10');
    });

    test('works from any local time zone representation of the instant', () {
      final a = ReviewWindow.of(DateTime.utc(2026, 10, 27, 5));
      final b = ReviewWindow.of(DateTime.parse('2026-10-27T08:00:00+03:00'));
      expect(a, b);
    });
  });
}
