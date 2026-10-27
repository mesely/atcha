import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../guides/domain/guide.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/domain/calendar.dart';
import '../../us/domain/milestones.dart';
import '../../us/presentation/us_providers.dart';
import '../data/monthly_review_repository.dart';
import '../domain/memento.dart';
import '../domain/review_entry_rules.dart';
import '../domain/review_items.dart';
import '../domain/review_models.dart';
import '../domain/review_serving.dart';
import '../domain/review_window.dart';

/// The review window right now, in Turkey's civil time. Read from the app's
/// clock, never from `DateTime.now()`.
final reviewWindowProvider = Provider<ReviewWindow>(
  (ref) => ReviewWindow.of(ref.watch(clockProvider)()),
);

/// The couple's postcards, newest first. Empty until a partner is connected;
/// a failure surfaces to whoever shows them.
final monthlyCardsProvider = FutureProvider.autoDispose<List<MonthlyCard>>((
  ref,
) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return const [];
  return ref.read(monthlyReviewRepositoryProvider).cards();
}, retry: (_, _) => null);

/// The review of a month as you see it, read-only. The flow itself uses
/// [reviewFlowProvider].
final reviewStateProvider = FutureProvider.autoDispose
    .family<ReviewState, String>((ref, monthKey) async {
      final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
      final month = parseMonthKey(monthKey);
      if (couple?.isConnected != true) return ReviewState(month: month);
      return ref.read(monthlyReviewRepositoryProvider).state(month);
    }, retry: (_, _) => null);

/// `2026-10` → October 2026 (UTC, day 1).
DateTime parseMonthKey(String key) {
  final parts = key.split('-');
  return DateTime.utc(int.parse(parts[0]), int.parse(parts[1]));
}

/// The local "Bu ay olmasın" for a month: hides the entry, tells no one.
String _hiddenKey(String monthKey) => 'monthly_review_hidden_$monthKey';

class ReviewHiddenController extends Notifier<Set<String>> {
  @override
  Set<String> build() => {
    for (final k in _storedKeys())
      if (ref.read(sharedPreferencesProvider).getBool(_hiddenKey(k)) == true) k,
  };

  Iterable<String> _storedKeys() sync* {
    final prefs = ref.read(sharedPreferencesProvider);
    for (final key in prefs.getKeys()) {
      if (key.startsWith('monthly_review_hidden_')) {
        yield key.substring('monthly_review_hidden_'.length);
      }
    }
  }

  Future<void> hide(String monthKey) async {
    state = {...state, monthKey};
    await ref
        .read(sharedPreferencesProvider)
        .setBool(_hiddenKey(monthKey), true);
  }
}

final reviewHiddenProvider =
    NotifierProvider<ReviewHiddenController, Set<String>>(
      ReviewHiddenController.new,
    );

/// What the entry widgets show: the kind, the month and the state behind it.
@immutable
class ReviewEntry {
  const ReviewEntry({required this.kind, required this.window, this.state});

  static const none = ReviewEntry(
    kind: ReviewEntryKind.none,
    window: ReviewWindow.none,
  );

  final ReviewEntryKind kind;
  final ReviewWindow window;
  final ReviewState? state;

  bool get visible => kind != ReviewEntryKind.none;
}

/// The entry for the current window: reads the review of the window's month
/// only inside the window; outside it reads nothing at all. A failed read
/// shows nothing (the entry is a courtesy, never an error).
final reviewEntryProvider = FutureProvider.autoDispose<ReviewEntry>((
  ref,
) async {
  final window = ref.watch(reviewWindowProvider);
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (window.isNone || window.month == null || couple?.isConnected != true) {
    return ReviewEntry.none;
  }
  final hidden = ref.watch(reviewHiddenProvider).contains(window.monthKey);
  if (hidden) return ReviewEntry.none;
  try {
    final state = await ref.watch(reviewStateProvider(window.monthKey).future);
    return ReviewEntry(
      kind: entryKind(window: window, state: state, connected: true),
      window: window,
      state: state,
    );
  } on Object {
    return ReviewEntry.none;
  }
}, retry: (_, _) => null);

/// Everything the review needs to serve a month: the couple's place in the
/// relationship and what was asked recently.
final reviewContextProvider = Provider.family<ReviewContext, DateTime>((
  ref,
  month,
) {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  final today = calendarDay(ref.watch(clockProvider)());
  final origin = storyOrigin(
    today: today,
    relationshipStart: couple?.relationshipStart,
    connectedAt: couple?.connectedAt,
  );
  final cards = ref.watch(monthlyCardsProvider).value ?? const [];
  return ReviewContext(
    relationshipMonth: relationshipMonthOf(origin, month),
    longDistance: couple?.longDistance ?? false,
    recentPlans: [
      for (final c in cards)
        if (c.month.isBefore(month) && c.plan.isNotEmpty) c.plan,
    ],
  );
});

// ── The flow ───────────────────────────────────────────────────────────────

/// The review as the flow holds it: what the server knows, and your answers
/// as typed (a draft that stays on screen even when a save is slow).
@immutable
class ReviewFlow {
  const ReviewFlow({required this.server, this.draft = const {}});

  final ReviewState server;

  /// Your answers by item key: the server's, then what you changed.
  final Map<String, ReviewAnswer> draft;

  ReviewFlow copyWith({
    ReviewState? server,
    Map<String, ReviewAnswer>? draft,
  }) => ReviewFlow(server: server ?? this.server, draft: draft ?? this.draft);

  /// The step to land on when (re)entering the private steps.
  int get resumeStep {
    for (final (i, k) in server.plan.indexed) {
      if (!draft.containsKey(k)) return i;
    }
    return server.plan.length;
  }
}

final reviewFlowProvider = AsyncNotifierProvider.autoDispose
    .family<ReviewFlowController, ReviewFlow, String>(
      ReviewFlowController.new,
      retry: (_, _) => null,
    );

class ReviewFlowController extends AsyncNotifier<ReviewFlow> {
  ReviewFlowController(this.monthKey);

  final String monthKey;

  DateTime get month => parseMonthKey(monthKey);
  MonthlyReviewRepository get _repo =>
      ref.read(monthlyReviewRepositoryProvider);

  @override
  Future<ReviewFlow> build() async {
    final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
    if (couple?.isConnected != true) {
      return ReviewFlow(server: ReviewState(month: month));
    }
    final server = await _repo.state(month);
    return ReviewFlow(
      server: server,
      draft: {for (final a in server.mine) a.key: a},
    );
  }

  ReviewFlow? get _current => state.value;

  void _apply(ReviewState server) {
    final c = _current;
    // Your typed answers win over a slower echo of the server's rows while
    // you are still answering; afterwards the server is the truth.
    final keepDraft = !server.submitted;
    state = AsyncData(
      ReviewFlow(
        server: server,
        draft: keepDraft && c != null
            ? {
                ...{for (final a in server.mine) a.key: a},
                ...c.draft,
              }
            : {for (final a in server.mine) a.key: a},
      ),
    );
  }

  /// Begins (or resumes) the review. The plan is the month's own; if the
  /// partner started first, theirs is read back.
  Future<void> start() async {
    final plan = planForMonth(month, ref.read(reviewContextProvider(month)));
    _apply(await _repo.start(month, plan));
  }

  /// Keeps [answer] on screen at once and saves it in the background. A save
  /// that fails changes nothing you see: [submit] sends every step again.
  void answer(ReviewAnswer answer) {
    final c = _current;
    if (c == null) return;
    state = AsyncData(c.copyWith(draft: {...c.draft, answer.key: answer}));
    unawaited(
      _repo.save(month, answer).then<void>((_) {}, onError: (Object _) {}),
    );
  }

  /// Sends all your answers and seals them. Steps never reached count as
  /// skipped. Throws an [AppFailure] when it cannot.
  Future<void> submit() async {
    final c = _current;
    if (c == null) return;
    final answers = [
      for (final k in c.server.plan) c.draft[k] ?? ReviewAnswer.skip(k),
    ];
    _apply(await _repo.submit(month, answers));
  }

  Future<void> chooseTopic(String topic) async =>
      _apply(await _repo.chooseTopic(month, topic));

  Future<void> done() async => _apply(await _repo.done(month));

  /// Writes the wish and the offer (the "after" items) once the answers are
  /// open. A blank line is not sent.
  Future<void> saveAfter(
    Map<String, String> lines, {
    required bool shared,
  }) async {
    ReviewState? last;
    for (final key in afterItemKeys) {
      final text = (lines[key] ?? '').trim();
      if (text.isEmpty) continue;
      last = await _repo.save(
        month,
        ReviewAnswer(key: key, body: text, shared: shared),
      );
    }
    if (last != null) _apply(last);
    ref.invalidate(monthlyCardsProvider);
  }

  /// Re-reads the review (a partner may have finished). Keeps what is on
  /// screen when the network fails.
  Future<void> refresh() async {
    final c = _current;
    if (c == null) {
      ref.invalidateSelf();
      return;
    }
    try {
      _apply(await _repo.state(month));
    } on Object {
      // Stale but usable.
    }
  }
}

// ── The collection ─────────────────────────────────────────────────────────

/// The collection of keepsakes, derived from what the server already holds:
/// the postcards, the journeys finished together and the milestones of the
/// story. Loads with the cards; a journey list that fails to load leaves the
/// rest in place.
final mementosProvider = FutureProvider.autoDispose<List<Memento>>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return const [];
  final today = ref.watch(usTodayProvider);
  final cards = await ref.watch(monthlyCardsProvider.future);
  // Journeys are a secondary read: never block the postcards on them.
  var journeys = const <GuideSessionSummary>[];
  try {
    journeys = [
      for (final s in await ref.watch(guideSessionsProvider.future))
        if (s.completed) s,
    ];
  } on Object {
    // The postcards and the milestones are still the collection.
  }
  final milestones = pastMilestones(
    today: today,
    relationshipStart: couple?.relationshipStart,
    connectedAt: couple?.connectedAt,
  );
  return buildMementos(
    cards: cards,
    journeys: journeys,
    milestones: milestones,
  );
}, retry: (_, _) => null);
