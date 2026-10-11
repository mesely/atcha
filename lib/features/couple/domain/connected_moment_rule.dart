import '../../session/domain/session_snapshot.dart';

/// How long after linking a fresh start (no earlier snapshot this run) still
/// counts as "just connected", e.g. the inviter reopening the app after the
/// partner joined while it was closed.
const connectedMomentWindow = Duration(hours: 48);

/// Whether the "Bağlandınız" moment should appear for this session change.
///
/// It appears once per couple ([seen] is persisted by the caller): when the
/// couple turns active while the app is watching, or on the first snapshot
/// of a run if the link is very recent and was never shown.
bool shouldShowConnectedMoment({
  required SessionSnapshot? previous,
  required SessionSnapshot? next,
  required bool seen,
  required DateTime now,
}) {
  if (seen || next == null || !next.isConnected) return false;
  if (previous != null) {
    return previous.userId == next.userId &&
        previous.couple?.isConnected != true;
  }
  final connectedAt = next.couple?.connectedAt;
  if (connectedAt == null) return false;
  final age = now.difference(connectedAt);
  return !age.isNegative && age < connectedMomentWindow;
}

/// Relationship calendar day: start is day 1; future dates are 0.
/// Inputs are calendar dates, not elapsed durations (immune to DST).
int daysTogether(DateTime start, DateTime today) {
  final a = DateTime.utc(start.year, start.month, start.day);
  final b = DateTime.utc(today.year, today.month, today.day);
  final days = b.difference(a).inDays;
  return days < 0 ? 0 : days + 1;
}
