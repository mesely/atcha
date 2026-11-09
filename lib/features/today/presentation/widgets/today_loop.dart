import 'package:flutter/foundation.dart';

import '../../../../design/design.dart' show RailState;
import '../../../together/presentation/couple_faces.dart';
import 'today_progress.dart';

/// Today's three: the warm-up and the question make the day's path, the game
/// is the optional encore (1.2).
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
