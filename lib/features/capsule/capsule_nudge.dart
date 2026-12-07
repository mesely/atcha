import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/storage/preferences.dart';
import '../../core/time/clock.dart';
import '../../design/design.dart';
import '../personalization/couple_context.dart';
import '../personalization/personalization_screen.dart' show livesApartProvider;
import 'capsule_data.dart';
import 'capsule_topics.dart';

/// "Bunu bir zaman kapsülüne koymak ister misiniz?" (Neşter IV): after the
/// week's quiz and after something played in Keşfet, a small paper that
/// opens the capsule's writing with a suggested topic (the writer can pick
/// another or their own). An invitation, never a step you owe.
/// The stages the capsule topics are chosen for: the couple's own
/// (`couple_context`) and "Ayrı evlerde yaşıyoruz".
final capsuleStagesProvider = Provider.autoDispose<List<String>>(
  (ref) => [
    ...?ref.watch(coupleContextProvider).value?.stages,
    if (ref.watch(livesApartProvider).value ?? false) 'lives_apart',
  ],
);

class CapsuleNudge extends ConsumerWidget {
  const CapsuleNudge({super.key, required this.source, this.champion});

  /// Where it is shown (`quiz`, `game`, `guide`): picks the line and the
  /// suggested topic.
  final String source;

  /// This week's quiz winner: the suggested topic is the moment itself.
  final String? champion;

  static const _shownKey = 'capsule_nudge_shown';

  /// Shown today already (it stays for the day), or not in the last 7 days;
  /// the first time it is due today is remembered on the device.
  static bool _due(WidgetRef ref, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final last = DateTime.tryParse(prefs.getString(_shownKey) ?? '');
      if (last != null && last != today && today.difference(last).inDays < 7) {
        return false;
      }
      if (last != today) {
        unawaited(prefs.setString(_shownKey, today.toIso8601String()));
      }
      return true;
    } on Object {
      return true;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = context.at;
    final l10n = context.l10n;
    // One capsule at a time: while yours is sealed there is nothing to ask.
    final capsule = ref.watch(capsuleStateProvider);
    if (capsule.value?.mine != null) return const SizedBox.shrink();
    final day = ref.watch(clockProvider)();
    final win = champion;
    // Outside the quiz, at most one suggestion a week: a card every evening
    // turns into wallpaper (and into a nudge).
    if (win == null && !_due(ref, day)) return const SizedBox.shrink();
    final offset = switch (source) {
      'quiz' => 1,
      'guide' => 2,
      _ => 0,
    };
    final stages = ref.watch(capsuleStagesProvider);
    final topic = capsuleTopicFor(day, offset: offset, stages: stages);
    final (title, prompt) = win != null
        ? (l10n.capsuleMomentQuizTitle, l10n.capsuleMomentQuizPrompt(win))
        : capsuleTopicsTr[topic];
    final route = win != null
        ? Routes.capsuleWrite(title: title, prompt: prompt)
        : Routes.capsuleWrite(topic: topic);
    // After a game or a journey it asks once, in one line, and the topic is
    // a prompt to write from (in the serif's italic), not a labelled field.
    final quiz = source == 'quiz';
    return LayoutBuilder(
      builder: (context, c) => AtPaper(
        key: const ValueKey('capsule-nudge'),
        width: c.maxWidth,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        tapes: const [AtTapeSpec(AtHue.lav, left: 28, tilt: -4)],
        over: const [
          Positioned(
            right: -6,
            top: -26,
            child: AtSticker(
              tilt: 8,
              child: AtObject('letter', AtHue.lav, size: 56),
            ),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(l10n.capsuleTitle, onPaper: true),
            const SizedBox(height: 8),
            Text(
              quiz ? l10n.capsuleNudgeTitle : l10n.capsuleNudgeToday,
              style: AtType.lead.copyWith(
                color: at.ink,
                fontSize: 20,
                height: 25 / 20,
              ),
            ),
            if (quiz) ...[
              const SizedBox(height: 6),
              Text(
                l10n.capsuleNudgeQuiz,
                style: AtType.small.copyWith(color: at.ink2, height: 1.4),
              ),
            ],
            const SizedBox(height: 10),
            if (quiz || win != null)
              Text(
                // After the quiz the moment itself is the topic: its
                // sentence, with the winner in it, says more than a title.
                win != null ? prompt : l10n.capsuleNudgeTopic(title),
                key: const ValueKey('capsule-nudge-topic'),
                style: AtType.cap.copyWith(
                  color: at.ink,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              Text(
                '\u201C$title\u201D',
                key: const ValueKey('capsule-nudge-topic'),
                style: AtType.lead.copyWith(
                  color: at.ink2,
                  fontSize: 17,
                  height: 23 / 17,
                  fontStyle: FontStyle.italic,
                ),
              ),
            const SizedBox(height: 14),
            AtButton(
              key: const ValueKey('capsule-nudge-write'),
              label: l10n.capsuleNudgeButton,
              icon: AtIcons.edit,
              onPressed: () => context.push(route),
            ),
          ],
        ),
      ),
    );
  }
}
