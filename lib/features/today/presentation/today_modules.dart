import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../dates/data/important_dates_repository.dart';
import '../../dates/domain/important_date.dart';
import '../../guides/data/guides_repository.dart';
import '../../guides/domain/guide.dart';
import '../../memories/data/memory_repository.dart';
import '../../play/data/play_repository.dart';
import '../../play/domain/game_session.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../question/domain/activity_item.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/data/us_repository.dart';
import '../../us/domain/timeline_entry.dart';

/// A round of a game waiting for your answers.
@immutable
class GameTurnModule {
  const GameTurnModule({required this.session, this.title});

  final SessionSummary session;
  final LocalizedText? title;
}

/// The next important date, close enough to look forward to.
@immutable
class UpcomingDateModule {
  const UpcomingDateModule({required this.date, required this.days});

  final ImportantDate date;
  final int days;
}

/// The latest memory, with its cover photo when there is one.
@immutable
class MemoryModule {
  const MemoryModule({required this.entry, this.coverUrl});

  final MemoryEntry entry;
  final String? coverUrl;
}

/// What Today offers under the hero, only what exists. Each part is read
/// on its own: one failing never hides the others.
@immutable
class TodayModules {
  const TodayModules({
    this.gameTurn,
    this.upcomingDate,
    this.memory,
    this.guide,
    this.premium = false,
  });

  final GameTurnModule? gameTurn;
  final UpcomingDateModule? upcomingDate;
  final MemoryModule? memory;
  final GuideSummary? guide;

  /// The couple is premium (asking your own question is open).
  final bool premium;

  bool get isEmpty =>
      gameTurn == null &&
      upcomingDate == null &&
      memory == null &&
      guide == null;
}

/// Dates further than this are not "upcoming" on Today.
const upcomingDateHorizonDays = 45;

/// How many timeline rows are read to find the latest memory.
const _memoryWindow = 30;

/// Today's supporting modules for a linked couple. Read-only use of the
/// Play, dates, memories, guides and Us repositories.
final todayModulesProvider = FutureProvider.autoDispose<TodayModules>((
  ref,
) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  final premium = ref.watch(isPremiumProvider);
  if (couple == null || !couple.isConnected) {
    return TodayModules(premium: premium);
  }
  final today = ref.read(clockProvider)();

  Future<T?> quietly<T>(Future<T?> Function() read) async {
    try {
      return await read();
    } on Object {
      return null;
    }
  }

  final results = await Future.wait<Object?>([
    quietly(() => _gameTurn(ref)),
    quietly(() => _upcomingDate(ref, today)),
    quietly(() => _memory(ref)),
    quietly(() => _guide(ref)),
  ]);
  return TodayModules(
    gameTurn: results[0] as GameTurnModule?,
    upcomingDate: results[1] as UpcomingDateModule?,
    memory: results[2] as MemoryModule?,
    guide: results[3] as GuideSummary?,
    premium: premium,
  );
}, retry: (_, _) => null);

Future<GameTurnModule?> _gameTurn(Ref ref) async {
  final play = ref.read(playRepositoryProvider);
  final sessions = await play.listSessions();
  SessionSummary? waiting;
  for (final s in sessions) {
    // Your partner is ahead: the round waits on you.
    if (s.yourTurn && s.partnerAnswered > s.myAnswered) {
      waiting = s;
      break;
    }
  }
  if (waiting == null) return null;
  LocalizedText? title;
  try {
    final catalog = await play.fetchCatalog();
    for (final g in catalog.games) {
      if (g.id == waiting.gameTypeId) title = g.title;
    }
  } on Object {
    // The family's own name is enough without the catalog.
  }
  return GameTurnModule(session: waiting, title: title);
}

Future<UpcomingDateModule?> _upcomingDate(Ref ref, DateTime today) async {
  final dates = await ref.read(importantDatesRepositoryProvider).fetch();
  final sorted = sortByNext(dates, today);
  if (sorted.isEmpty) return null;
  final next = sorted.first.nextOccurrence(today);
  if (next == null) return null;
  final days = daysBetween(today, next);
  if (days > upcomingDateHorizonDays) return null;
  return UpcomingDateModule(date: sorted.first, days: days);
}

Future<MemoryModule?> _memory(Ref ref) async {
  final rows = await ref
      .read(usRepositoryProvider)
      .fetchTimeline(limit: _memoryWindow);
  MemoryEntry? latest;
  for (final r in rows) {
    if (r is MemoryEntry) {
      latest = r;
      break;
    }
  }
  if (latest == null) return null;
  String? url;
  final cover = latest.coverPath;
  if (cover != null) {
    try {
      url = await ref.read(memoryRepositoryProvider).signedUrl(cover);
    } on Object {
      url = null;
    }
  }
  return MemoryModule(entry: latest, coverUrl: url);
}

Future<GuideSummary?> _guide(Ref ref) async {
  final catalog = await ref.read(guidesRepositoryProvider).fetchCatalog();
  GuideSummary? pick;
  // One in progress first, then one you haven't done, then any open one.
  for (final g in catalog.guides) {
    if (g.activeSessionId != null) return g;
  }
  for (final g in catalog.guides) {
    if (!g.locked && g.completedCount == 0) {
      pick ??= g;
    }
  }
  if (pick != null) return pick;
  for (final g in catalog.guides) {
    if (!g.locked) return g;
  }
  return null;
}
