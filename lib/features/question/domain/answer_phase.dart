import 'activity_item.dart';
import 'pending_answer.dart';

/// Where the answer flow stands for one item.
///
///   compose      nothing written yet (or the last attempt never left)
///   locked       you answered (or it is on its way); your partner's answer
///                stays closed
///   revealReady  both answered; the answers have not been opened here yet
///   revealed     opened: both answers, outcomes and reactions
enum AnswerPhase { compose, locked, revealReady, revealed }

/// Pure decision for the answer screen. [pending] counts as answered so the
/// screen moves on instantly, offline and after a restart. [openedHere] is
/// true once the reveal has played in this session.
///
/// The server stays the gate: `revealed` only says the partner's row will
/// come back from the API, never that the client may show anything else.
AnswerPhase answerPhase({
  required ItemStatus status,
  PendingAnswer? pending,
  bool openedHere = false,
}) {
  if (status.revealed || status.bothAnswered) {
    return status.myOpened || openedHere
        ? AnswerPhase.revealed
        : AnswerPhase.revealReady;
  }
  if (status.myAnswered || pending != null) return AnswerPhase.locked;
  return AnswerPhase.compose;
}
