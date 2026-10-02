import 'package:flutter/widgets.dart';

import '../../../core/text/tr_case.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../domain/activity_item.dart';

/// The seven faces of a daily item, as Today and the answer screen frame
/// them. One component family, seven personalities: each has its own
/// eyebrow, art object, accent hue and composition on the paper.
enum DailyFace {
  /// The classic open (or multiple-choice) question.
  question,

  /// Two options, opposed: the split.
  wouldYouRather,

  /// How are you, on a 1–5 scale: the track.
  checkIn,

  /// Answer for yourself, then guess your partner: two steps.
  prediction,

  /// Do one small thing together, then write a line: the ticket.
  tinyChallenge,

  /// A small memory: the polaroid.
  memoryPrompt,

  /// A slower question meant to be talked through: the quote.
  conversation;

  /// The face of [item]: its daily presentation, or (game, guide and custom
  /// items) the closest match for its answer format.
  static DailyFace of(ActivityItem item) => switch (item.presentation) {
    DailyPresentation.question => question,
    DailyPresentation.prediction => prediction,
    DailyPresentation.wouldYouRather => wouldYouRather,
    DailyPresentation.checkIn => checkIn,
    DailyPresentation.memoryPrompt => memoryPrompt,
    DailyPresentation.tinyChallenge => tinyChallenge,
    DailyPresentation.conversation => conversation,
    null => item.format == AnswerFormat.binary ? wouldYouRather : question,
  };

  /// The 3D object that stands beside the paper.
  AtchaObject get object => switch (this) {
    question => AtchaObject.thoughtBalloon,
    wouldYouRather => AtchaObject.balanceScale,
    checkIn => AtchaObject.sunBehindCloud,
    prediction => AtchaObject.crystalBall,
    tinyChallenge => AtchaObject.bullseye,
    memoryPrompt => AtchaObject.camera,
    conversation => AtchaObject.couchAndLamp,
  };

  /// The format's hue: the stage glow, the eyebrow dot, a selected outline.
  /// Restrained family inks, so every face stays inside the wine world.
  Color accent(AtchaColors colors) => switch (this) {
    question => colors.rose,
    wouldYouRather => colors.family(AtchaFamily.wouldYouRather).ink,
    checkIn => colors.family(AtchaFamily.guess).ink,
    prediction => colors.family(AtchaFamily.predict).ink,
    tinyChallenge => colors.family(AtchaFamily.thisOrThat).ink,
    memoryPrompt => colors.family(AtchaFamily.whatWouldYouDo).ink,
    conversation => colors.rose,
  };

  /// The format's name, as the first part of the eyebrow.
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      question => l10n.faceQuestion,
      wouldYouRather => l10n.faceWouldYouRather,
      checkIn => l10n.faceCheckIn,
      prediction => l10n.facePrediction,
      tinyChallenge => l10n.faceTinyChallenge,
      memoryPrompt => l10n.faceMemory,
      conversation => l10n.faceConversation,
    };
  }

  /// The hero's call to action before you answered.
  String action(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      question || conversation => l10n.todayAnswer,
      wouldYouRather => l10n.faceActionPick,
      checkIn => l10n.faceActionCheckIn,
      prediction => l10n.faceActionPredict,
      tinyChallenge => l10n.faceActionChallenge,
      memoryPrompt => l10n.faceActionMemory,
    };
  }
}

/// A tiny challenge reads "Bugün … Sonra yaz: …": the thing to do, then
/// the line both of you reveal. Splits it so the paper can show the two
/// parts as a ticket and its stub; null when the prompt has no such part.
(String challenge, String reflection)? splitChallenge(String prompt) {
  for (final marker in const ['Sonra yaz:', 'Then write:']) {
    final at = prompt.indexOf(marker);
    if (at > 0) {
      final challenge = prompt.substring(0, at).trim();
      final reflection = prompt.substring(at + marker.length).trim();
      if (challenge.isEmpty || reflection.isEmpty) return null;
      return (challenge, _capitalize(reflection));
    }
  }
  return null;
}

String _capitalize(String s) => s.isEmpty
    ? s
    : '${trUpper(String.fromCharCode(s.runes.first))}'
          '${String.fromCharCodes(s.runes.skip(1))}';
