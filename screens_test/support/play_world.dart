import '../../test/fakes/play_showcase.dart';
import '../../test/fakes/showcase_fixtures.dart';
import 'world.dart';

export '../../test/fakes/play_showcase.dart';

/// Oyna's full seed catalogs on top of a [ScreenWorld]: all themes with
/// their art, all guides with their steps, date ideas with art.
extension PlayWorld on ScreenWorld {
  /// Fills themes, guides and ideas from the seed for a free (or
  /// [premium]) couple. Call after `premium()` when both apply.
  void seedPlay({bool premium = false}) {
    packs.catalog = PlayShowcase.packCatalog(premium: premium);
    guides
      ..catalog = PlayShowcase.guideCatalog(premium: premium)
      ..guides = PlayShowcase.guides();
    ideas.ideas = PlayShowcase.dateIdeas(premium: premium);
  }

  /// A started guide [guideId] as [activityId]: answer step positions in
  /// [mine] / [partner] are answered; [opened] ones were revealed here.
  void startedGuide(
    String guideId, {
    String activityId = 'guide-act-1',
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
    Map<int, Map<String, Object?>> myAnswers = const {},
    Map<int, Map<String, Object?>> partnerAnswers = const {},
  }) {
    final session = PlayShowcase.guideSession(
      guideId,
      activityId: activityId,
      mine: mine,
      partner: partner,
      opened: opened,
    );
    guides.sessions[activityId] = session;
    for (final item in session.session.items) {
      answers.put(item);
    }
    for (final e in myAnswers.entries) {
      answers.answers.add(
        Showcase.answer(
          PlayShowcase.itemId(activityId, e.key),
          Showcase.me,
          e.value,
        ),
      );
    }
    for (final e in partnerAnswers.entries) {
      answers.answers.add(
        Showcase.answer(
          PlayShowcase.itemId(activityId, e.key),
          Showcase.partnerId,
          e.value,
        ),
      );
    }
  }
}
