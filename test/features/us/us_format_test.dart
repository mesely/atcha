import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/us/domain/insight_facts.dart';
import 'package:atcha/features/us/domain/milestones.dart';
import 'package:atcha/features/us/presentation/us_format.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final tr = lookupAppLocalizations(const Locale('tr'));
  final en = lookupAppLocalizations(const Locale('en'));

  CoupleClock clock(MilestoneKind kind, int value, int days) => CoupleClock(
    dayNumber: 1,
    next: Milestone(kind: kind, date: DateTime.utc(2027), value: value),
    daysUntilNext: days,
  );

  group('horizonText', () {
    test('days, weeks, months; never a countdown alarm', () {
      expect(
        horizonText(tr, clock(MilestoneKind.dayCount, 100, 12)),
        '100. gününüze 12 gün',
      );
      expect(
        horizonText(tr, clock(MilestoneKind.anniversary, 2, 19)),
        '2. yılınıza 3 hafta',
      );
      expect(
        horizonText(tr, clock(MilestoneKind.dayCount, 1000, 188)),
        '1000. gününüze 6 ay',
      );
      expect(
        horizonText(tr, clock(MilestoneKind.anniversary, 3, 1)),
        '3. yılınız yarın',
      );
      expect(
        horizonText(tr, clock(MilestoneKind.dayCount, 500, 1)),
        '500. gününüz yarın',
      );
    });

    test('English pluralises', () {
      expect(
        horizonText(en, clock(MilestoneKind.dayCount, 100, 13)),
        'Day 100 in 13 days',
      );
      expect(
        horizonText(en, clock(MilestoneKind.anniversary, 1, 14)),
        'Year 1 in 2 weeks',
      );
    });

    test('nothing without a next milestone', () {
      expect(horizonText(tr, CoupleClock.none), isNull);
    });
  });

  group('milestone text', () {
    Milestone m(MilestoneKind kind, [int value = 0]) =>
        Milestone(kind: kind, date: DateTime.utc(2025, 4, 19), value: value);

    test('Turkish numerals and labels', () {
      String both(Milestone x) =>
          '${milestoneNumeral(tr, x)} ${milestoneLabel(tr, x)}';
      expect(both(m(MilestoneKind.dayCount, 100)), '100. gününüz');
      expect(both(m(MilestoneKind.anniversary, 2)), '2. yılınız');
      expect(
        both(m(MilestoneKind.answersTogether, 50)),
        '50 soruyu birlikte cevapladınız',
      );
      expect(both(m(MilestoneKind.firstAnswer)), 'İlk cevabınız');
      expect(both(m(MilestoneKind.onThisDay, 1)), '1 yıl önce bugün');
      expect(
        both(m(MilestoneKind.storyStart, 1)),
        '1. gün · Hikâyeniz başladı',
      );
      expect(
        both(m(MilestoneKind.connected, 525)),
        "525. gün · Atcha'da buluştunuz",
      );
      expect(both(m(MilestoneKind.connected)), "2025 Atcha'da buluştunuz");
    });

    test('English', () {
      expect(
        milestoneLabel(en, m(MilestoneKind.anniversary, 1)),
        'year together',
      );
      expect(
        milestoneLabel(en, m(MilestoneKind.connected, 1)),
        'Day one · you joined Atcha HS together',
      );
      expect(milestoneNumeral(en, m(MilestoneKind.onThisDay, 2)), '2 years');
    });
  });

  test('insight sentences', () {
    expect(
      insightSentence(tr, const AnsweredTogetherFact(21), 'tr'),
      '21 soruyu birlikte cevapladınız.',
    );
    expect(
      insightSentence(
        tr,
        const TopPackFact(LocalizedText({'tr': 'Gelecek', 'en': 'Future'})),
        'tr',
      ),
      'En çok Gelecek hakkında konuştunuz.',
    );
    expect(
      insightSentence(tr, const SameChoiceFact(7, 10), 'tr'),
      'Seçmeli sorularda 7/10 aynı şeyi seçtiniz.',
    );
    expect(
      insightSentence(tr, const MemoriesAddedFact(3), 'tr'),
      '3 anı eklediniz.',
    );
    expect(
      insightSentence(tr, const GamesCompletedFact(6), 'tr'),
      '6 oyun tamamladınız.',
    );
    expect(
      insightSentence(en, const MemoriesAddedFact(1), 'en'),
      'You added 1 memory.',
    );
  });

  test('tone labels', () {
    expect(toneLabel(tr, Tone.deep), 'Derin');
    expect(toneLabel(tr, Tone.flirty), 'Flörtöz');
  });
}
