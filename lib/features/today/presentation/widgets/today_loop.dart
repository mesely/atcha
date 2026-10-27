import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import '../../../../design/design.dart' show RailState;
import '../../../together/presentation/couple_faces.dart';
import 'today_progress.dart';

/// Today's three, as one ordered set: the thing that matters most now is
/// the focus; the others are quiet rows. Pure data, so the order is tested
/// without widgets.
enum TodaySlot { question, quiz, game }

/// Where one of Today's three stands, already reduced to what the screen
/// needs.
@immutable
class TodayEntry {
  const TodayEntry({
    required this.slot,
    required this.label,
    required this.title,
    required this.status,
    required this.cta,
    required this.you,
    required this.partner,
    required this.onOpen,
    this.subtitle,
    this.topicId,
    this.step = TodayStep.open,
    this.gameTypeId,
    this.locked = false,
    this.unread = 0,
    this.ready = false,
    this.done = false,
    this.waitingForPartner = false,
    this.partnerStarted = false,
    this.myStarted = false,
    this.partnerHere = false,
  });

  final TodaySlot slot;

  /// "Günün sorusu" / "Bugünün Quiz'i" / "Bugünün Oyunu".
  final String label;

  /// The question, or the family's name.
  final String title;

  /// The topic of a round ("Birlikte yaşam"), so the row says what it is
  /// about before it opens. Never the question itself.
  final String? subtitle;

  /// The topic's pack id: its medallion and hue.
  final String? topicId;

  /// Where the two of you are, for the progress rail.
  final TodayStep step;

  /// One line about the two of you ("Hilal bekleniyor", "Sonuçlar açık").
  final String status;

  /// The action on the focus card ("Cevapla", "Oyna", "Cevapları aç").
  final String cta;
  final FaceState you;
  final FaceState partner;
  final VoidCallback onOpen;
  final String? gameTypeId;
  final bool locked;
  final int unread;

  /// Both answered, not opened here yet.
  final bool ready;

  /// Both finished (revealed).
  final bool done;

  /// You finished; your partner hasn't.
  final bool waitingForPartner;

  /// Your partner already answered something you haven't.
  final bool partnerStarted;

  /// You started (a round left halfway).
  final bool myStarted;

  /// Your partner has this very thing open right now.
  final bool partnerHere;

  /// How much this deserves the focus now. Relationship value first: an
  /// answer waiting to be opened, then your partner waiting on you, then
  /// the day's question (the item that turns into conversation), then the
  /// rounds; waiting and finished things sink.
  int get priority {
    if (locked) return -1;
    if (done) return unread > 0 ? 40 : 10;
    if (waitingForPartner) return 20;
    return switch (slot) {
      TodaySlot.question => ready ? 100 : (partnerStarted ? 90 : 70),
      TodaySlot.quiz => partnerStarted ? 86 : (myStarted ? 76 : 62),
      TodaySlot.game => partnerStarted ? 85 : (myStarted ? 75 : 61),
    };
  }

  /// Something you can do now (not just look at).
  bool get actionable => priority >= 60;

  /// Nobody has touched it: it is open for either of you to start.
  bool get untouched =>
      !locked &&
      !done &&
      !waitingForPartner &&
      !ready &&
      !partnerStarted &&
      !myStarted;
}

/// Whether the open card rotates by the day. Under `flutter test` it does not
/// (every screen test would otherwise depend on the date of its fixture); the
/// test of the rotation itself switches it on.
abstract final class TodayRotation {
  static bool enabled =
      kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST');
}

/// Which of the three leads on a day when nothing has started: the day's
/// question on most days, the quiz and the game now and then, so the open
/// card is not always the same kind of thing. Fixed by the day, so it holds
/// all day and is the same on both phones.
TodaySlot todayLead(DateTime day) {
  const turns = [
    TodaySlot.question,
    TodaySlot.quiz,
    TodaySlot.question,
    TodaySlot.game,
  ];
  final n = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2026)).inDays;
  return turns[n % turns.length];
}

/// [entries] in the order Today picks its focus: the most important first.
/// Ties keep the given order (question, quiz, game). [lead] is the slot whose
/// turn it is to be the open card: it wins only over things that are all still
/// untouched (anything you started, anything waiting on you or ready to open
/// stays ahead of it).
List<TodayEntry> todayOrder(List<TodayEntry> entries, {TodaySlot? lead}) {
  int rank(TodayEntry e) =>
      e.priority + (e.slot == lead && e.untouched ? 12 : 0);
  final indexed = [for (final (i, e) in entries.indexed) (i, e)];
  indexed.sort((a, b) {
    final p = rank(b.$2).compareTo(rank(a.$2));
    return p != 0 ? p : a.$1.compareTo(b.$1);
  });
  return [for (final (_, e) in indexed) e];
}

/// The progress rail's state for each of the day's steps, in the day's order:
/// both done is `both`, your part alone is `mine`, and the first step still
/// open for you (and not locked) is `current`; the others wait.
List<RailState> todayRailStates(
  List<TodayStep> steps, {
  Set<int> locked = const {},
}) {
  final states = <RailState>[];
  var currentGiven = false;
  for (final (i, step) in steps.indexed) {
    if (step == TodayStep.both) {
      states.add(RailState.both);
    } else if (step == TodayStep.mine) {
      states.add(RailState.mine);
    } else if (!currentGiven && !locked.contains(i)) {
      currentGiven = true;
      states.add(RailState.current);
    } else {
      states.add(RailState.upcoming);
    }
  }
  return states;
}
