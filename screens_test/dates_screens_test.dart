import 'support/screens.dart';

/// Önemli günler: the list, empty, and the add / edit sheet.
void main() {
  surface('dates', () {
    shot(
      'list',
      note: 'Birthdays, the first date, a one-off move.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
    );

    shot(
      'empty',
      note: 'Nothing added yet.',
      world: () => ScreenWorld.couple()..dates.dates.clear(),
      at: Routes.importantDates,
    );

    shot(
      'add_sheet',
      note: 'Adding a date.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) => s.tapText(s.t.datesAdd),
    );

    shot(
      'add_sheet_typed',
      note: 'Adding a date, title typed.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) async {
        await s.tapText(s.t.datesAdd);
        await s.type('Barcelona tatili');
      },
    );

    shot(
      'edit_sheet',
      note: 'Editing "İlk buluşma".',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) => s.tapText('İlk buluşma', last: true),
    );

    shot(
      'delete_confirm',
      note: 'Deleting a date asks first.',
      world: ScreenWorld.couple,
      at: Routes.importantDates,
      act: (s) async {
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
