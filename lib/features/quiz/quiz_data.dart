import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/realtime/broadcast_channels.dart';
import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../question/domain/activity_item.dart' show LocalizedText;

/// One option of a quiz bracket.
@immutable
class QuizOption {
  const QuizOption({required this.id, required this.label});

  factory QuizOption.fromJson(Map<String, Object?> json) => QuizOption(
    id: '${json['id']}',
    label: LocalizedText.fromJson(json['label']),
  );

  final String id;
  final LocalizedText label;
}

/// Haftanın Quizi (Neşter IV, `weekly_quiz` / `quiz_run_json`): a 16 or 32
/// option elimination bracket the two of you play together, live. Each of
/// you taps one of the pair on the table; the option you both tap goes on.
@immutable
class QuizRun {
  const QuizRun({
    required this.setId,
    required this.title,
    required this.subtitle,
    required this.size,
    required this.roundSize,
    required this.match,
    required this.matchesInRound,
    required this.played,
    required this.total,
    this.a,
    this.b,
    this.myPick,
    this.partnerPick,
    this.readyMe = false,
    this.readyPartner = false,
    this.invitedByMe = false,
    this.invitedByPartner = false,
    this.started = false,
    this.finished = false,
    this.champion,
    this.finalCoin = false,
    this.n = 1,
  });

  factory QuizRun.fromJson(Map<String, Object?> json) {
    final set = (json['set'] as Map?)?.cast<String, Object?>() ?? const {};
    QuizOption? opt(Object? v) =>
        v is Map ? QuizOption.fromJson(v.cast<String, Object?>()) : null;
    return QuizRun(
      setId: '${set['id']}',
      title: LocalizedText.fromJson(set['title']),
      subtitle: LocalizedText.fromJson(set['subtitle']),
      size: (set['size'] as num?)?.toInt() ?? 16,
      roundSize: (json['round_size'] as num?)?.toInt() ?? 16,
      match: (json['match'] as num?)?.toInt() ?? 0,
      matchesInRound: (json['matches_in_round'] as num?)?.toInt() ?? 8,
      played: (json['played'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 15,
      a: opt(json['a']),
      b: opt(json['b']),
      myPick: json['my_pick'] as String?,
      partnerPick: json['partner_pick'] as String?,
      readyMe: json['ready_me'] == true,
      readyPartner: json['ready_partner'] == true,
      invitedByMe: json['invited_by_me'] == true,
      invitedByPartner: json['invited_by_partner'] == true,
      started: json['started'] == true,
      finished: json['finished'] == true,
      champion: opt(json['champion']),
      finalCoin: json['final_coin'] == true,
      n: (json['n'] as num?)?.toInt() ?? 1,
    );
  }

  final String setId;
  final LocalizedText title;
  final LocalizedText subtitle;
  final int size;

  /// How many options are still in play: 32, 16, 8 (çeyrek final), 4 (yarı
  /// final), 2 (final).
  final int roundSize;
  final int match;
  final int matchesInRound;
  final int played;
  final int total;
  final QuizOption? a;
  final QuizOption? b;
  final String? myPick;
  final String? partnerPick;
  final bool readyMe;
  final bool readyPartner;
  final bool invitedByMe;
  final bool invitedByPartner;
  final bool started;
  final bool finished;
  final QuizOption? champion;

  /// The final went to a coin toss.
  final bool finalCoin;
  final int n;

  /// You both tapped, but different options: you talk, one of you changes.
  bool get apart =>
      myPick != null && partnerPick != null && myPick != partnerPick;
}

@immutable
class QuizState {
  const QuizState({
    required this.available,
    this.run,
    this.doneThisWeek = false,
    this.more = false,
  });

  factory QuizState.fromJson(Map<String, Object?> json) => QuizState(
    available: json['available'] != false,
    run: json['run'] is Map
        ? QuizRun.fromJson((json['run']! as Map).cast())
        : null,
    doneThisWeek: json['done_this_week'] == true,
    more: json['more'] == true,
  );

  final bool available;
  final QuizRun? run;
  final bool doneThisWeek;

  /// There is a set you have not played yet (for "Bir quiz daha").
  final bool more;
}

/// For Keşfet: has this week's quiz been played (it makes nothing).
@immutable
class QuizSummary {
  const QuizSummary({
    this.doneThisWeek = false,
    this.inProgress = false,
    this.champion,
  });

  factory QuizSummary.fromJson(Map<String, Object?> json) => QuizSummary(
    doneThisWeek: json['done_this_week'] == true,
    inProgress: json['in_progress'] == true,
    champion: json['champion'] == null
        ? null
        : LocalizedText.fromJson(json['champion']),
  );

  final bool doneThisWeek;
  final bool inProgress;
  final LocalizedText? champion;
}

abstract interface class QuizRepository {
  Future<QuizState> current({bool newRun = false});
  Future<QuizSummary> summary();
  Future<QuizRun> ready({bool ready = true});
  Future<QuizRun> pick(String optionId);

  /// "Yazı tura": only while you two tapped different options.
  Future<QuizRun> coin();

  /// Sends the invitation; returns when the next one can go.
  Future<DateTime> invite();
}

class SupabaseQuizRepository implements QuizRepository {
  SupabaseQuizRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, Object?>> _call(
    String fn, [
    Map<String, Object?>? params,
  ]) async {
    try {
      final json = await _client.rpc<Object?>(fn, params: params);
      if (json is! Map) throw const UnknownFailure();
      return json.cast<String, Object?>();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<QuizState> current({bool newRun = false}) async =>
      QuizState.fromJson(await _call('weekly_quiz', {'p_new': newRun}));

  @override
  Future<QuizSummary> summary() async =>
      QuizSummary.fromJson(await _call('weekly_quiz_summary'));

  @override
  Future<QuizRun> ready({bool ready = true}) async =>
      QuizRun.fromJson(await _call('quiz_ready', {'p_ready': ready}));

  @override
  Future<QuizRun> pick(String optionId) async =>
      QuizRun.fromJson(await _call('quiz_pick', {'p_option': optionId}));

  @override
  Future<QuizRun> coin() async => QuizRun.fromJson(await _call('quiz_coin'));

  @override
  Future<DateTime> invite() async {
    final json = await _call('quiz_invite');
    return DateTime.tryParse('${json['available_at']}')?.toLocal() ??
        DateTime.now().add(quizInviteCooldown);
  }
}

const quizInviteCooldown = Duration(minutes: 10);

final quizRepositoryProvider = Provider<QuizRepository>(
  (ref) => SupabaseQuizRepository(ref.watch(supabaseClientProvider)),
);

final quizSummaryProvider = FutureProvider.autoDispose<QuizSummary>(
  (ref) => ref.watch(quizRepositoryProvider).summary(),
);

/// "Something changed in our quiz" and "come and play": Realtime broadcast
/// between the two phones (nothing stored, no content in the message).
abstract interface class QuizSignal {
  Stream<void> changes(String coupleId);
  Stream<void> invites(String coupleId);

  /// A quick reaction from your partner while you two are apart on a pair
  /// (an index of [quizReactionCount]; no text travels).
  Stream<int> reactions(String coupleId);
  void ping(String coupleId);
  void invite(String coupleId);
  void react(String coupleId, int reaction);
}

/// "Ciddi misin?", "İkna et beni", "Tamam, seninki olsun".
const quizReactionCount = 3;

class SupabaseQuizSignal implements QuizSignal {
  SupabaseQuizSignal(this._channels);

  final BroadcastChannels _channels;

  static String _name(String coupleId) => 'quiz:$coupleId';

  @override
  Stream<void> changes(String coupleId) =>
      _channels.listen(_name(coupleId), 'changed', onSubscribed: true);

  @override
  Stream<void> invites(String coupleId) =>
      _channels.listen(_name(coupleId), 'invite');

  @override
  Stream<int> reactions(String coupleId) {
    final out = StreamController<int>();
    final subs = <StreamSubscription<void>>[];
    out
      ..onListen = () {
        for (var i = 0; i < quizReactionCount; i++) {
          subs.add(
            _channels.listen(_name(coupleId), 'react_$i').listen((_) {
              out.add(i);
            }),
          );
        }
      }
      ..onCancel = () async {
        for (final s in subs) {
          await s.cancel();
        }
      };
    return out.stream;
  }

  @override
  void react(String coupleId, int reaction) =>
      _channels.send(_name(coupleId), 'react_$reaction');

  @override
  void ping(String coupleId) => _channels.send(_name(coupleId), 'changed');

  @override
  void invite(String coupleId) => _channels.send(_name(coupleId), 'invite');
}

class NoQuizSignal implements QuizSignal {
  const NoQuizSignal();
  @override
  Stream<void> changes(String coupleId) => const Stream.empty();
  @override
  Stream<void> invites(String coupleId) => const Stream.empty();
  @override
  Stream<int> reactions(String coupleId) => const Stream.empty();
  @override
  void ping(String coupleId) {}
  @override
  void invite(String coupleId) {}
  @override
  void react(String coupleId, int reaction) {}
}

final quizSignalProvider = Provider<QuizSignal>((ref) {
  try {
    return SupabaseQuizSignal(ref.watch(broadcastChannelsProvider));
  } on Object {
    return const NoQuizSignal();
  }
});
