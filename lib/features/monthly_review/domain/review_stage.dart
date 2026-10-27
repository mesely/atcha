import 'review_models.dart';

/// Where in the review a person is. The server's state fixes the earliest
/// stage; the person moves on by their own taps.
enum ReviewStage {
  /// What this is, and the contract: private first, then opened together.
  intro,

  /// The private steps, one at a time.
  answering,

  /// Sealed in an envelope until the partner has finished.
  waiting,

  /// The answers open side by side.
  reveal,

  /// Choosing what to talk about (or nothing).
  topic,

  /// The app steps back; the conversation happens off the phone.
  pause,

  /// After "Konuştuk": a wish and an offer, both optional.
  afterTalk,

  /// The month in a few lines and the postcard.
  summary,
}

/// The stage a person lands on when they open the review.
ReviewStage initialStage(ReviewState s) {
  if (!s.exists || !s.started) return ReviewStage.intro;
  if (!s.submitted) return ReviewStage.answering;
  if (!s.revealed) return ReviewStage.waiting;
  if (s.done) return ReviewStage.summary;
  return s.topic == null ? ReviewStage.reveal : ReviewStage.pause;
}

/// The five chapters of the path, in order.
enum ReviewChapter {
  answers,
  envelope,
  opening,
  talk,
  seal;

  /// Where the chapter's marker sits along the path (0…1).
  double get position => index / (ReviewChapter.values.length - 1);
}

/// How far along the path a person is (0…1): the line fills toward the next
/// marker as steps are taken. During the private steps it covers the first
/// quarter, a step at a time.
double pathProgress(ReviewStage stage, {int step = 0, int steps = 8}) {
  const quarter = 0.25;
  switch (stage) {
    case ReviewStage.intro:
      return 0;
    case ReviewStage.answering:
      if (steps <= 0) return 0;
      return quarter * (step.clamp(0, steps) / steps);
    case ReviewStage.waiting:
      return quarter;
    case ReviewStage.reveal:
      return 0.5;
    case ReviewStage.topic:
      return 0.5 + quarter * 0.5;
    case ReviewStage.pause:
      return 0.75;
    case ReviewStage.afterTalk:
      return 0.75 + quarter * 0.5;
    case ReviewStage.summary:
      return 1;
  }
}

/// The chapter a stage belongs to.
ReviewChapter chapterOf(ReviewStage stage) => switch (stage) {
  ReviewStage.intro || ReviewStage.answering => ReviewChapter.answers,
  ReviewStage.waiting => ReviewChapter.envelope,
  ReviewStage.reveal || ReviewStage.topic => ReviewChapter.opening,
  ReviewStage.pause || ReviewStage.afterTalk => ReviewChapter.talk,
  ReviewStage.summary => ReviewChapter.seal,
};

/// How many of the six segments at the top of the flow are filled (0…6).
/// The first is the introduction, the three after it the private steps (a
/// step at a time inside them), then the envelope and the opening. Null
/// where the page shows no bar (the talk and the card). Not a score: it only
/// says where you are.
double? barFill(ReviewStage stage, {int step = 0, int steps = 8}) {
  switch (stage) {
    case ReviewStage.intro:
      return 1;
    case ReviewStage.answering:
      if (steps <= 0) return 1;
      return 1 + 3 * ((step + 1).clamp(1, steps) / steps);
    case ReviewStage.waiting:
      return 5;
    case ReviewStage.reveal:
      return 6;
    case ReviewStage.topic:
    case ReviewStage.pause:
    case ReviewStage.afterTalk:
    case ReviewStage.summary:
      return null;
  }
}
