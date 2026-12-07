import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/preferences.dart';
import '../../design/design.dart';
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
  String? line,
}) async {
  if (!Celebrations.enabled || !context.mounted) return;
  try {
    if (!await ref.read(celebratedProvider).take(key)) return;
    final streak = await coupleStreak(ref);
    if (!context.mounted) return;
    final l10n = context.l10n;
    final said =
        line ??
        (streak == 1 ? l10n.celebrateStreakFirst : l10n.celebrateWellDone);
    await showAtCelebration(
      context,
      line: said,
      continueLabel: l10n.celebrateContinue,
      semanticsLabel: l10n.celebrateSemantics(
        streak > 0 ? '${l10n.celebrateStreakDays(streak)}. $said' : said,
      ),
      count: streak > 0 ? streak : null,
      countLabel: streak > 0 ? l10n.celebrateStreakUnit : null,
    );
  } on Object {
    // The screen went away while this was being decided: no party.
  }
}

