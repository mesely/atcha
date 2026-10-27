import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../design/design.dart';
import '../domain/talk_clock.dart';
import '../domain/together.dart';

/// The human word for the day a conversation is meant for: "Bu akşam",
/// "Bugün", "Yarın", or the weekday ("Cumartesi"). Empty without a time.
String talkDayWord(BuildContext context, DateTime? at, DateTime now) {
  final l10n = context.l10n;
  return switch (talkWhen(at, now)) {
    TalkWhen.none => '',
    TalkWhen.tonight => l10n.talkCardTonight,
    TalkWhen.today => l10n.talkCardToday,
    TalkWhen.tomorrow => l10n.talkCardTomorrow,
    TalkWhen.later => _weekday(context, at!),
  };
}

String _weekday(BuildContext context, DateTime at) {
  final tag = Localizations.localeOf(context).toLanguageTag();
  return toBeginningOfSentenceCase(DateFormat.EEEE(tag).format(at), tag) ?? '';
}

/// "Yarın 21.00'de konuşalım mı?": the whole invitation for a time, the day
/// first so the sentence reads on its own.
String talkInvitation(BuildContext context, DateTime at, DateTime now) {
  final day = talkWhen(at, now) == TalkWhen.today
      ? ''
      : '${talkDayWord(context, at, now)} ';
  return context.l10n.talkAtQuestion('$day${talkClockAt(at)}');
}

/// The small line above a saved conversation's words: when it is meant for,
/// or what kind of keeping it is.
String talkEyebrow(BuildContext context, TalkTopic topic, DateTime now) {
  final l10n = context.l10n;
  if (topic.atTime != null) return talkDayWord(context, topic.atTime, now);
  return topic.topicText == null ? l10n.talkCardBackTo : l10n.talkCardWanted;
}
