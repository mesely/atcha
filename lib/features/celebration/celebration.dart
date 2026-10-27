import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/preferences.dart';
import '../../design/design.dart';
import '../discuss/domain/discussion.dart';
import '../play/domain/topic_bond.dart';
import '../play/presentation/hub/bond_blocks.dart' show bondStageName;
import '../play/presentation/hub/theme_providers.dart';
import '../play/presentation/play_format.dart';
import '../us/calendar/calendar_data.dart';

/// The parties are on, except under `flutter test` (a dialog and its timers
/// would sit in the way of every screen test); a test of the party itself
/// switches it on.
abstract final class Celebrations {
  static bool enabled =
      !kIsWeb && !Platform.environment.containsKey('FLUTTER_TEST');
}

/// What has been celebrated already, kept on this phone: a result opened
/// tomorrow, or a screen drawn twice, never throws the same party again.
final celebratedProvider = Provider<Celebrated>(
  (ref) => Celebrated(ref.read(sharedPreferencesProvider)),
);

class Celebrated {
  Celebrated(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'celebrated.keys';
  static const _keep = 300;

  List<String> get _all => _prefs.getStringList(_key) ?? const <String>[];

  bool has(String key) => _all.contains(key);

  /// Marks [key] as celebrated. Returns false when it already was.
  Future<bool> take(String key) async {
    final all = [..._all];
    if (all.contains(key)) return false;
    all.add(key);
    final kept = all.length > _keep ? all.sublist(all.length - _keep) : all;
    await _prefs.setStringList(_key, kept);
    return true;
  }
}

/// The couple's streak (days in a row with the day's question opened by both),
/// read fresh from the server; 0 when it cannot be read in a moment.
Future<int> coupleStreak(WidgetRef ref) async {
  const request = (month: null, day: null, offset: 0);
  try {
    ref.invalidate(coupleCalendarProvider(request));
    final calendar = await ref
        .read(coupleCalendarProvider(request).future)
        .timeout(const Duration(seconds: 3));
    return calendar?.streak ?? 0;
  } on Object {
    return 0;
  }
}

/// The party for finishing something together: the streak counted up, a line
/// of thanks. [key] makes it happen once (a round, a day, a journey).
Future<void> celebrateStreak(
  BuildContext context,
  WidgetRef ref, {
  required String key,
}) async {
  if (!Celebrations.enabled || !context.mounted) return;
  try {
    if (!await ref.read(celebratedProvider).take(key)) return;
    final streak = await coupleStreak(ref);
    if (!context.mounted) return;
    final l10n = context.l10n;
    final line = streak == 1
        ? l10n.celebrateStreakFirst
        : l10n.celebrateWellDone;
    await showAtCelebration(
      context,
      line: line,
      continueLabel: l10n.celebrateContinue,
      semanticsLabel: l10n.celebrateSemantics(
        streak > 0 ? '${l10n.celebrateStreakDays(streak)}. $line' : line,
      ),
      count: streak > 0 ? streak : null,
      countLabel: streak > 0 ? l10n.celebrateStreakUnit : null,
    );
  } on Object {
    // The screen went away while this was being decided: no party.
  }
}

/// A round just opened: when it carried the couple into a new stage of its
/// bond in that topic (a new star), the star is celebrated. Only for a round
/// of the last few hours, and once.
Future<void> celebrateLevelUp(
  BuildContext context,
  WidgetRef ref, {
  required DiscussionSummary summary,
  required int answered,
}) async {
  if (!Celebrations.enabled) return;
  final packId = summary.packId;
  final at = summary.at;
  if (!summary.revealed || packId == null || answered <= 0) return;
  if (at != null && DateTime.now().difference(at) > const Duration(hours: 6)) {
    return;
  }
  final key = 'level:${summary.id}';
  if (ref.read(celebratedProvider).has(key)) return;
  try {
    ref.invalidate(topicBondsProvider);
    final bonds = await ref.read(topicBondsProvider.future);
    final catalog = await ref.read(packCatalogProvider.future);
    final pack = catalog.pack(packId);
    if (pack == null) return;
    final together = bonds[packId] ?? 0;
    final after = TopicBond(together: together, total: pack.questionCount);
    final before = TopicBond(
      together: math.max(0, together - answered),
      total: pack.questionCount,
    );
    // Whatever the outcome, this round has been looked at.
    if (!await ref.read(celebratedProvider).take(key)) return;
    if (after.stage.index <= before.stage.index) return;
    if (!context.mounted) return;
    final l10n = context.l10n;
    final stage = bondStageName(l10n, after.stage);
    final title = l10n.celebrateLevelUp(stage);
    final topic = l10n.celebrateLevelUpTopic(localized(context, pack.title));
    await showAtCelebration(
      context,
      line: l10n.celebrateWellDone,
      continueLabel: l10n.celebrateContinue,
      semanticsLabel: l10n.celebrateSemantics('$title. $topic'),
      bonusTitle: title,
      bonusLine: topic,
    );
  } on Object {
    // A party is never worth an error on the result.
  }
}
