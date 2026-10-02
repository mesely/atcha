import 'package:atcha/features/dates/domain/important_date.dart';

import 'support/screens.dart';

/// Önemli günler: the countdown hero, this month / later / passed, the
/// anniversary row, empty, and the add / edit sheet.
void main() {
  surface('dates', () {
    shot(
      'list',
      note:
          'Emre’s birthday in 10 days as the hero; the anniversary on '
          'glass; later; nothing passed.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
    );

    shot(
      'list_full',
      note: 'The whole page.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      fullPage: true,
      devices: {'iphone15', 'web_desktop'},
    );

    shot(
      'rich',
      note: 'Late October: two days this month, a passed one-off (quieter).',
      world: () => ScreenWorld.couple()
        ..dates.dates.addAll([
          ImportantDate(
            id: 'd6',
            title: 'Cadılar bayramı partisi',
            date: DateTime(2026, 10, 31),
            recurring: false,
          ),
          ImportantDate(
            id: 'd7',
            title: 'Defne’nin doğum günü',
            date: DateTime(1998, 10, 28),
            kind: DateKind.birthday,
          ),
          ImportantDate(
            id: 'd8',
            title: 'İzmir konseri',
            date: DateTime(2026, 9, 12),
            recurring: false,
          ),
        ]),
      at: Routes.importantDates,
      fullPage: true,
      devices: {'iphone15', 'android_small'},
    );

    shot(
      'today',
      note: 'The day itself: "Bugün", the party popper.',
      world: () => ScreenWorld.couple()..now = DateTime(2026, 11, 3, 9),
      at: Routes.importantDates,
    );

    shot(
      'anniversary',
      note: 'The relationship anniversary is next: it takes the hero.',
      world: () => ScreenWorld.couple()
        ..now = DateTime(2026, 11, 5, 9)
        ..dates.dates.removeWhere((d) => d.id == 'd2'),
      at: Routes.importantDates,
    );

    shot(
      'empty',
      note: 'Nothing added yet: the anniversary still counts down.',
      world: () => ScreenWorld.couple()..dates.dates.clear(),
      at: Routes.importantDates,
    );

    shot(
      'add_sheet',
      note: 'Adding a date: kind as art tiles.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) => s.tapText(s.t.datesAdd),
    );

    shot(
      'add_sheet_typed',
      note: 'Adding a date, title typed, birthday chosen.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) async {
        await s.tapText(s.t.datesAdd);
        await s.type('Barcelona tatili');
        await s.tapText(s.t.datesKindBirthday, last: true);
      },
    );

    shot(
      'edit_sheet',
      note: 'Editing "Ankara’ya taşınma".',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) async {
        await s.scrollTo(find.text('Ankara’ya taşınma'));
        await s.tapText('Ankara’ya taşınma', last: true);
      },
    );

    shot(
      'delete_confirm',
      note: 'Deleting a date asks first.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) async {
        await s.scrollTo(find.text('Ankara’ya taşınma'));
        await s.tapText('Ankara’ya taşınma', last: true);
        await s.tapText(s.t.datesDeleteConfirm, last: true);
      },
    );

    shot(
      'loading',
      note: 'First load.',
      world: () => ScreenWorld.couple()..dates.gate = Completer<void>(),
      at: Routes.importantDates,
    );

    shot(
      'error',
      note: 'Could not load.',
      world: () =>
          ScreenWorld.couple()..dates.fetchFailure = const OfflineFailure(),
      at: Routes.importantDates,
    );
  });
}
