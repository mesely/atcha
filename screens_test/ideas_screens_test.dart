import 'package:atcha/design/components/selection.dart';

import 'support/play_world.dart';
import 'support/screens.dart';

/// Buluşma fikirleri: browsing, facets, saved, empty states and the
/// close-up sheet.
void main() {
  ScreenWorld couple() => ScreenWorld.couple()..seedPlay();

  surface('ideas', () {
    shot(
      'all',
      note: 'Free couple: featured idea, saved shelf, short ones, mosaic.',
      world: couple,
      at: Routes.dateIdeas,
    );

    shot(
      'all_full',
      note: 'The whole browsing view (about four screens).',
      world: couple,
      at: Routes.dateIdeas,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'filtered',
      note: 'Outside + romantic: result count and the mosaic.',
      world: couple,
      at: Routes.dateIdeas,
      act: (s) async {
        await s.tapText(s.t.ideasTagDisarida);
        await s.tapText(s.t.ideasTagRomantik);
        for (final label in [s.t.ideasTagDisarida, s.t.ideasTagRomantik]) {
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is AtchaChip &&
                  widget.label == label &&
                  widget.selected,
            ),
            findsOneWidget,
          );
        }
      },
    );

    shot(
      'no_results',
      note: 'Facets that match nothing.',
      world: couple,
      at: Routes.dateIdeas,
      act: (s) async {
        await s.tapText(s.t.ideasTagUzakMesafe);
        await s.tapText(s.t.ideasTagKultur);
        await s.tapText(s.t.ideasTagYemek);
        for (final label in [
          s.t.ideasTagUzakMesafe,
          s.t.ideasTagKultur,
          s.t.ideasTagYemek,
        ]) {
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is AtchaChip &&
                  widget.label == label &&
                  widget.selected,
            ),
            findsOneWidget,
          );
        }
        expect(find.text(s.t.ideasEmptyTitle), findsOneWidget);
      },
    );

    shot(
      'saved',
      note: 'Only the saved ideas.',
      world: couple,
      at: Routes.dateIdeas,
      act: (s) => s.tapText(s.t.ideasSavedFilter),
    );

    shot(
      'saved_empty',
      note: 'Nothing saved yet.',
      world: () => couple()..ideas.saved.clear(),
      at: Routes.dateIdeas,
      act: (s) => s.tapText(s.t.ideasSavedFilter),
    );

    shot(
      'sheet',
      note: 'An idea close up.',
      world: couple,
      at: Routes.dateIdeas,
      act: (s) => s.tapText('Gün batımı yürüyüşü'),
    );

    shot(
      'premium_full',
      note: 'Premium couple: every idea, no invitation card.',
      world: () => ScreenWorld.couple()
        ..premium()
        ..seedPlay(premium: true),
      at: Routes.dateIdeas,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'loading',
      note: 'First load.',
      world: () => couple()..ideas.gate = Completer<void>(),
      at: Routes.dateIdeas,
    );

    shot(
      'error',
      note: 'Could not load.',
      world: () => couple()..ideas.fetchFailure = const OfflineFailure(),
      at: Routes.dateIdeas,
    );
  });
}
