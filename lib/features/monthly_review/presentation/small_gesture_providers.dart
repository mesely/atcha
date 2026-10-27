import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../../us/presentation/us_providers.dart';
import '../domain/small_gesture.dart';
import 'monthly_review_providers.dart';

/// What the small gesture shows right now: the ideas still open and the one
/// on the page. Empty until the partner has written something and you have
/// the card.
@immutable
class SmallGestureView {
  const SmallGestureView({this.open = const [], this.current});

  static const none = SmallGestureView();

  /// Ideas not done and not put off for today.
  final List<GestureIdea> open;
  final GestureIdea? current;

  bool get hasOpen => current != null;
}

/// What is remembered on this phone: ideas you did (with the day), the day
/// you said "Bugün olmasın", and which idea "Başka bir fikir" has moved to
/// today. Never sent anywhere.
///
/// TODO(jest): a record that reaches the partner (or the server) would need
/// an RPC; the 1.1 migrations have none, so "Yaptım" stays local and quiet.
@immutable
class GestureLocal {
  const GestureLocal({
    this.done = const {},
    this.notToday,
    this.rotationDay,
    this.rotation = 0,
  });

  /// idea id → the day it was done (`2026-11-03`).
  final Map<String, String> done;
  final String? notToday;
  final String? rotationDay;
  final int rotation;

  GestureLocal copyWith({
    Map<String, String>? done,
    String? notToday,
    String? rotationDay,
    int? rotation,
  }) => GestureLocal(
    done: done ?? this.done,
    notToday: notToday ?? this.notToday,
    rotationDay: rotationDay ?? this.rotationDay,
    rotation: rotation ?? this.rotation,
  );
}

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const _kDone = 'small_gesture_done';
const _kNotToday = 'small_gesture_not_today';
const _kRotationDay = 'small_gesture_rotation_day';
const _kRotation = 'small_gesture_rotation';

class GestureLocalController extends Notifier<GestureLocal> {
  @override
  GestureLocal build() {
    final prefs = ref.read(sharedPreferencesProvider);
    var done = <String, String>{};
    try {
      final raw = prefs.getString(_kDone);
      if (raw != null) {
        done = {
          for (final e in (jsonDecode(raw) as Map).entries)
            '${e.key}': '${e.value}',
        };
      }
    } on Object {
      // A damaged note is a forgotten one.
    }
    return GestureLocal(
      done: done,
      notToday: prefs.getString(_kNotToday),
      rotationDay: prefs.getString(_kRotationDay),
      rotation: prefs.getInt(_kRotation) ?? 0,
    );
  }

  Future<void> markDone(GestureIdea idea, DateTime today) async {
    final done = {...state.done, idea.id: _day(today)};
    state = state.copyWith(done: done);
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kDone, jsonEncode(done));
  }

  Future<void> hideToday(DateTime today) async {
    state = state.copyWith(notToday: _day(today));
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kNotToday, _day(today));
  }

  /// "Başka bir fikir": the next open idea, for the rest of today.
  Future<void> another(DateTime today, int openCount) async {
    final day = _day(today);
    final base = state.rotationDay == day ? state.rotation : 0;
    final next = openCount <= 0 ? 0 : (base + 1) % openCount;
    state = state.copyWith(rotationDay: day, rotation: next);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kRotationDay, day);
    await prefs.setInt(_kRotation, next);
  }
}

final gestureLocalProvider =
    NotifierProvider<GestureLocalController, GestureLocal>(
      GestureLocalController.new,
    );

/// The small gesture for today. Reads nothing from this phone until there is
/// an idea to show, so a couple with none costs nothing.
final smallGestureProvider = Provider.autoDispose<SmallGestureView>((ref) {
  final cards = ref.watch(monthlyCardsProvider).value ?? const [];
  final today = ref.watch(usTodayProvider);
  final ideas = gestureIdeas(cards, today);
  if (ideas.isEmpty) return SmallGestureView.none;
  final local = ref.watch(gestureLocalProvider);
  if (local.notToday == _day(today)) return SmallGestureView.none;
  final open = [
    for (final i in ideas)
      if (!local.done.containsKey(i.id)) i,
  ];
  if (open.isEmpty) return SmallGestureView.none;
  final at = local.rotationDay == _day(today) ? local.rotation : 0;
  return SmallGestureView(open: open, current: open[at % open.length]);
});
