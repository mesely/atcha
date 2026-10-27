import 'review_models.dart';
import 'review_window.dart';

/// What the review shows in Keşfet (and, as a thin line, under Today).
enum ReviewEntryKind {
  /// Nothing at all.
  none,

  /// An invitation to begin.
  invite,

  /// You began and have not sent your answers.
  resume,

  /// Your answers are in the envelope; the partner has not finished.
  waiting,

  /// The answers are open; no topic chosen yet.
  opened,

  /// A topic is chosen; the conversation is next.
  talk,

  /// The two days after the month: a quiet row, never promoted.
  quiet,
}

/// What to show for the window and where the couple stands.
///
/// Calm by rule: nothing before the window or once the month is done, no
/// countdown, no second entry for a month that is finished (its postcard
/// lives in Biz). [hidden] is the couple's own "Bu ay olmasın" (local, never
/// told to the partner). [state] is null while loading or when it could not
/// be read: nothing is shown rather than a guess.
ReviewEntryKind entryKind({
  required ReviewWindow window,
  required ReviewState? state,
  required bool connected,
  bool hidden = false,
}) {
  if (!connected || window.isNone || hidden || state == null) {
    return ReviewEntryKind.none;
  }
  // Finished for you (your tap) or sealed: the month is not promoted again.
  if (state.done || state.sealed) return ReviewEntryKind.none;
  if (window.isGrace) return ReviewEntryKind.quiet;
  if (!state.exists || !state.started) return ReviewEntryKind.invite;
  if (!state.submitted) return ReviewEntryKind.resume;
  if (!state.revealed) return ReviewEntryKind.waiting;
  return state.topic == null ? ReviewEntryKind.opened : ReviewEntryKind.talk;
}

/// The thin line under Today's closure appears only when there is something
/// for you to do, and only inside the window itself.
bool showsOnToday(ReviewEntryKind kind, ReviewWindow window) =>
    window.isOpen &&
    (kind == ReviewEntryKind.invite ||
        kind == ReviewEntryKind.resume ||
        kind == ReviewEntryKind.opened ||
        kind == ReviewEntryKind.talk);
