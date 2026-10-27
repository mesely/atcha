// How the app writes a time you could sit down to talk: "21.00", and the same
// with its Turkish locative so a sentence can say "21.00'de" without a suffix
// glued onto a placeholder.

String _two(int n) => n.toString().padLeft(2, '0');

/// "21.00", "20.30".
String talkClock(DateTime t) => '${_two(t.hour)}.${_two(t.minute)}';

/// The locative ending (-de, -da, -te, -ta) of the last word a clock time is
/// read with: 21.00 is read "yirmi bir" (-de), 20.30 "yirmi otuz" (-da),
/// 19.15 "on dokuz on beş" (-te).
String _locative(int n) {
  // Units 1–9: bir iki üç dört beş altı yedi sekiz dokuz.
  const units = ['da', 'de', 'de', 'te', 'te', 'te', 'da', 'de', 'de', 'da'];
  // Tens 10–50: on yirmi otuz kırk elli.
  const tens = ['da', 'da', 'de', 'da', 'ta', 'de'];
  final unit = n % 10;
  if (unit != 0) return units[unit];
  // sıfır (0) and the round tens.
  return tens[n ~/ 10];
}

/// "21.00'de", "20.30'da", "19.15'te", "22.40'ta".
///
/// A round hour is read by its hour, anything else by its minutes.
String talkClockAt(DateTime t) {
  final spoken = t.minute == 0 ? t.hour : t.minute;
  return "${talkClock(t)}'${_locative(spoken)}";
}

/// The next time the clock shows [hour]:[minute] after [now] (today if it is
/// still ahead by at least a minute, otherwise tomorrow).
DateTime nextClock(DateTime now, int hour, int minute) {
  final today = DateTime(now.year, now.month, now.day, hour, minute);
  return today.isAfter(now.add(const Duration(minutes: 1)))
      ? today
      : DateTime(now.year, now.month, now.day + 1, hour, minute);
}

/// When a saved conversation is meant for, in words the card can use. The
/// words themselves are the screen's (Turkish, human): "Bu akşam", "Yarın".
enum TalkWhen { none, tonight, today, tomorrow, later }

/// How [at] sits against [now]: tonight (from 17:00), later today, tomorrow,
/// or another day. [TalkWhen.none] without a time.
TalkWhen talkWhen(DateTime? at, DateTime now) {
  if (at == null) return TalkWhen.none;
  // Calendar days (UTC dates, so a 23-hour day never rounds to none).
  final today = DateTime.utc(now.year, now.month, now.day);
  final day = DateTime.utc(at.year, at.month, at.day);
  final days = day.difference(today).inDays;
  if (days == 0) return at.hour >= 17 ? TalkWhen.tonight : TalkWhen.today;
  if (days == 1) return TalkWhen.tomorrow;
  return TalkWhen.later;
}
