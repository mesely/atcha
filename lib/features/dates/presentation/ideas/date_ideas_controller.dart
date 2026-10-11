import 'dart:async';

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/realtime/couple_pulse.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../memories/data/photo_processor.dart';
import '../../../session/presentation/session_controller.dart';
import '../../data/date_ideas_repository.dart';
import '../../domain/date_idea.dart';

final dateIdeasProvider =
    AsyncNotifierProvider.autoDispose<DateIdeasController, DateIdeasData>(
      DateIdeasController.new,
      retry: dateIdeasRetry,
    );

/// Two quick retries, then the error shows with its retry action. Riverpod's
/// default (ten retries, about 38 s) kept Keşfet's ideas shelf and this page
/// in "loading" for half a minute on a flaky connection.
Duration? dateIdeasRetry(int retryCount, Object error) =>
    retryCount < 2 ? Duration(milliseconds: 600 * (retryCount + 1)) : null;

/// Loads the ideas and keeps the saved set, toggled optimistically.
class DateIdeasController extends AsyncNotifier<DateIdeasData> {
  @override
  Future<DateIdeasData> build() {
    ref
      ..watch(sessionProvider.select((s) => s.value?.couple?.id))
      // The partner saved or changed a plan: read the plans again.
      ..watch(pulseProvider(PulseTopic.plans));
    // A failed load is never sticky: Keşfet keeps this provider alive, so
    // coming back to the app retries a load that had failed.
    final lifecycle = AppLifecycleListener(
      onResume: () {
        if (state.hasError && !state.isLoading) ref.invalidateSelf();
      },
    );
    ref.onDispose(lifecycle.dispose);
    return ref.watch(dateIdeasRepositoryProvider).fetch();
  }

  /// Saves or forgets [id]. Reverts and rethrows when the server refuses.
  Future<void> toggle(String id) async {
    final current = state.value;
    if (current == null) return;
    final save = !current.saved.contains(id);
    state = AsyncData(
      current.withSaved(
        save ? {...current.saved, id} : ({...current.saved}..remove(id)),
      ),
    );
    try {
      await ref.read(dateIdeasRepositoryProvider).setSaved(id, saved: save);
      if (save) {
        unawaited(
          ref.read(analyticsProvider).track(AnalyticsEvent.dateIdeaSaved),
        );
      }
    } on Object {
      if (ref.mounted) {
        state = AsyncData((state.value ?? current).withSaved(current.saved));
      }
      rethrow;
    }
  }

  /// Saves [ideaId] as a plan with [draft]. A [newPhoto] is processed like a
  /// memory photo (orientation applied, metadata stripped, bounded size),
  /// uploaded into the plan's folder and then attached. Returns the plan.
  Future<DatePlan> savePlan(
    String ideaId,
    PlanDraft draft, {
    Uint8List? newPhoto,
  }) async {
    final repo = ref.read(dateIdeasRepositoryProvider);
    var plan = await repo.savePlan(ideaId, draft);
    if (newPhoto != null) {
      final couple = ref.read(sessionProvider).value?.couple?.id;
      if (couple == null) throw const UnknownFailure();
      final processed = await ref
          .read(photoProcessorProvider)
          .process(newPhoto);
      final path = await repo.uploadPlanPhoto(
        coupleId: couple,
        planId: plan.planId,
        photo: processed,
      );
      plan = await repo.savePlan(ideaId, draft.copyWith(photoPath: path));
    }
    if (ref.mounted) {
      final current = state.value;
      if (current != null) state = AsyncData(current.withPlan(plan));
    }
    if (draft.when != null || draft.venue != null || newPhoto != null) {
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.dateIdeaSaved),
      );
    }
    return plan;
  }
}

String ideaTagLabel(AppLocalizations l10n, IdeaTag tag) => switch (tag) {
  IdeaTag.evde => l10n.ideasTagEvde,
  IdeaTag.disarida => l10n.ideasTagDisarida,
  IdeaTag.ucretsiz => l10n.ideasTagUcretsiz,
  IdeaTag.dusukButce => l10n.ideasTagDusukButce,
  IdeaTag.ortaButce => l10n.ideasTagOrtaButce,
  IdeaTag.kisa => l10n.ideasTagKisa,
  IdeaTag.spontane => l10n.ideasTagSpontane,
  IdeaTag.romantik => l10n.ideasTagRomantik,
  IdeaTag.eglenceli => l10n.ideasTagEglenceli,
  IdeaTag.yemek => l10n.ideasTagYemek,
  IdeaTag.kultur => l10n.ideasTagKultur,
  IdeaTag.uzakMesafe => l10n.ideasTagUzakMesafe,
};

IconData ideaTagIcon(IdeaTag tag) => switch (tag) {
  IdeaTag.evde => AtchaIcons.home,
  IdeaTag.disarida => AtchaIcons.outdoors,
  IdeaTag.ucretsiz => AtchaIcons.free,
  IdeaTag.dusukButce => AtchaIcons.lowBudget,
  IdeaTag.ortaButce => AtchaIcons.midBudget,
  IdeaTag.kisa => AtchaIcons.timer,
  IdeaTag.spontane => AtchaIcons.spontaneous,
  IdeaTag.romantik => AtchaIcons.heart,
  IdeaTag.eglenceli => AtchaIcons.fun,
  IdeaTag.yemek => AtchaIcons.food,
  IdeaTag.kultur => AtchaIcons.culture,
  IdeaTag.uzakMesafe => AtchaIcons.longDistance,
};

/// The order the facet chips appear in: where, then what it costs, then
/// what it feels like.
const ideaFacets = [
  IdeaTag.evde,
  IdeaTag.disarida,
  IdeaTag.romantik,
  IdeaTag.eglenceli,
  IdeaTag.kisa,
  IdeaTag.spontane,
  IdeaTag.yemek,
  IdeaTag.kultur,
  IdeaTag.uzakMesafe,
  IdeaTag.ucretsiz,
  IdeaTag.dusukButce,
  IdeaTag.ortaButce,
];

const _placeGroup = {IdeaTag.evde, IdeaTag.disarida};
const _budgetGroup = {IdeaTag.ucretsiz, IdeaTag.dusukButce, IdeaTag.ortaButce};

/// Budget is single-select; places are intentionally multi-select.
Set<IdeaTag> toggleIdeaFacet(Set<IdeaTag> selected, IdeaTag tag) {
  final next = {...selected};
  if (next.remove(tag)) return next;
  if (_budgetGroup.contains(tag)) next.removeAll(_budgetGroup);
  return next..add(tag);
}

/// Multi-select filtering: within "where" and within "budget" any chosen
/// facet will do (at home or outside); every other chosen facet must
/// apply, so adding a mood always narrows.
bool ideaMatches(DateIdea idea, Set<IdeaTag> selected) {
  final places = selected.intersection(_placeGroup);
  final budgets = selected.intersection(_budgetGroup);
  final rest = selected.difference(_placeGroup).difference(_budgetGroup);
  if (places.isNotEmpty && idea.tags.intersection(places).isEmpty) {
    return false;
  }
  if (budgets.isNotEmpty && idea.tags.intersection(budgets).isEmpty) {
    return false;
  }
  return idea.tags.containsAll(rest);
}

/// Short enough for the "kısa ve tatlı" shelf.
bool ideaIsShort(DateIdea idea) =>
    (idea.minutes != null && idea.minutes! <= 60) ||
    (idea.minutes == null && idea.tags.contains(IdeaTag.kisa));

/// `45 dk`, `2 sa`; null when the catalog doesn't say.
String? ideaDurationLabel(AppLocalizations l10n, DateIdea idea) {
  final m = idea.minutes;
  if (m == null || m <= 0) return null;
  if (m < 90) return l10n.ideasMinutes(m);
  return l10n.ideasHours((m / 60).round());
}

String ideaBudgetLabel(AppLocalizations l10n, DateIdea idea) =>
    switch (idea.budget) {
      0 => l10n.ideasBudgetFree,
      1 => l10n.ideasBudgetLow,
      _ => l10n.ideasBudgetMid,
    };

IconData ideaBudgetIcon(DateIdea idea) => switch (idea.budget) {
  0 => AtchaIcons.free,
  1 => AtchaIcons.lowBudget,
  _ => AtchaIcons.midBudget,
};

/// At home or outside (the first place tag), if any.
IdeaTag? ideaPlace(DateIdea idea) {
  for (final p in IdeaTag.places) {
    if (idea.tags.contains(p)) return p;
  }
  return null;
}

/// Compact metadata for cards: duration, budget, place.
List<(IconData?, String)> ideaMeta(
  AppLocalizations l10n,
  DateIdea idea, {
  bool place = true,
}) {
  final duration = ideaDurationLabel(l10n, idea);
  final where = ideaPlace(idea);
  return [
    if (duration != null) (AtchaIcons.waiting, duration),
    (ideaBudgetIcon(idea), ideaBudgetLabel(l10n, idea)),
    if (place && where != null) (ideaTagIcon(where), ideaTagLabel(l10n, where)),
  ];
}
