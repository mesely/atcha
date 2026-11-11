import 'dart:async';

import 'package:atcha/features/question/domain/activity_item.dart'
    show LocalizedText;
import 'package:atcha/features/quiz/quiz_data.dart';

/// Fakes for Haftanın Quizi's widget tests and goldens.
QuizOption quizOpt(String id, String tr) =>
    QuizOption(id: id, label: LocalizedText({'tr': tr}));

QuizRun quizRun({
  bool started = false,
  bool finished = false,
  bool readyMe = false,
  bool readyPartner = false,
  String? myPick,
  String? partnerPick,
  bool invitedByMe = false,
}) => QuizRun(
  setId: 'qz_olmazsa_olmaz',
  title: const LocalizedText({'tr': 'İlişkide olmazsa olmaz'}),
  subtitle: const LocalizedText({'tr': 'Sizce hangisi sona kalır?'}),
  size: 16,
  roundSize: started ? 8 : 16,
  match: 1,
  matchesInRound: 4,
  played: started ? 8 : 0,
  total: 15,
  a: quizOpt('o1', 'Birbirine güvenmek'),
  b: quizOpt('o2', 'Birlikte gülebilmek'),
  myPick: myPick,
  partnerPick: partnerPick,
  readyMe: readyMe,
  readyPartner: readyPartner,
  invitedByMe: invitedByMe,
  started: started,
  finished: finished,
  champion: finished ? quizOpt('o1', 'Birbirine güvenmek') : null,
);

class FakeQuiz implements QuizRepository {
  FakeQuiz(this.run, {this.more = true});

  QuizRun run;
  bool more;
  final picks = <String>[];
  int invites = 0;
  int readies = 0;
  bool? lastNew;

  @override
  Future<QuizState> current({bool newRun = false}) async {
    lastNew = newRun;
    return QuizState(
      available: true,
      run: run,
      doneThisWeek: run.finished,
      more: more,
    );
  }

  @override
  Future<QuizSummary> summary() async => QuizSummary(
    doneThisWeek: run.finished,
    inProgress: run.started && !run.finished,
    champion: run.champion?.label,
  );

  @override
  Future<QuizRun> ready({bool ready = true}) async {
    readies++;
    return run = quizRun(readyMe: true, readyPartner: run.readyPartner);
  }

  @override
  Future<QuizRun> pick(String optionId) async {
    picks.add(optionId);
    return run = quizRun(
      started: true,
      myPick: optionId,
      partnerPick: run.partnerPick,
    );
  }

  int coins = 0;

  @override
  Future<QuizRun> coin() async {
    coins++;
    return run = quizRun(started: true);
  }

  @override
  Future<DateTime> invite() async {
    invites++;
    return DateTime(2026, 10, 2, 10, 10);
  }
}

class FakeQuizSignal implements QuizSignal {
  final invited = <String>[];
  final changed = StreamController<void>.broadcast();

  @override
  Stream<void> changes(String coupleId) => changed.stream;
  @override
  Stream<void> invites(String coupleId) => const Stream.empty();
  @override
  void ping(String coupleId) {}
  @override
  void invite(String coupleId) => invited.add(coupleId);

  final reacted = <int>[];
  final incoming = StreamController<int>.broadcast();

  @override
  Stream<int> reactions(String coupleId) => incoming.stream;

  @override
  void react(String coupleId, int reaction) => reacted.add(reaction);
}
