import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/offline/connectivity.dart';
import 'package:atcha/core/offline/outbox_provider.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/features/dates/data/date_ideas_repository.dart';
import 'package:atcha/features/discuss/data/discussion_repository.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/play/data/play_repository.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/question/data/answer_repository.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_discussion_repository.dart';
import '../../fakes/fake_entitlement_repository.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/recording_analytics.dart';
import '../../helpers/pump.dart';

/// Everything a Play screen reads, faked in memory.
class PlayKit {
  PlayKit({
    SessionSnapshot? session,
    FakePlayRepository? play,
    FakeDateIdeasRepository? ideas,
    FakeDiscussionRepository? discussion,
    bool premium = false,
  }) : session = session ?? TestSessions.connected(),
       play = play ?? FakePlayRepository(),
       ideas = ideas ?? FakeDateIdeasRepository(),
       discussion = discussion ?? FakeDiscussionRepository(),
       entitlement = FakeEntitlementRepository(
         premium ? const Entitlement(isPremium: true) : Entitlement.free,
       );

  final SessionSnapshot session;
  final FakePlayRepository play;
  final FakeDateIdeasRepository ideas;
  final FakeEntitlementRepository entitlement;

  /// Reactions, verdicts and "opened" marks from the results deck.
  final answers = FakeAnswerRepository();

  /// The conversation and side-by-side results a finished round embeds.
  final FakeDiscussionRepository discussion;
  final server = FakeRpcServer();
  final analytics = RecordingAnalytics();
  bool online = true;

  Future<List<Override>> overrides() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return [
      sharedPreferencesProvider.overrideWithValue(prefs),
      sessionRepositoryProvider.overrideWithValue(
        FakeSessionRepository(session),
      ),
      playRepositoryProvider.overrideWithValue(play),
      answerRepositoryProvider.overrideWithValue(answers),
      discussionRepositoryProvider.overrideWithValue(discussion),
      dateIdeasRepositoryProvider.overrideWithValue(ideas),
      entitlementRepositoryProvider.overrideWithValue(entitlement),
      outboxProvider.overrideWithValue(
        testOutbox(server: server, isOnline: () => online),
      ),
      isOnlineProvider.overrideWithValue(online),
      analyticsProvider.overrideWithValue(analytics),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 2, 10)),
    ];
  }
}

Future<void> pumpPlay(
  WidgetTester tester,
  PlayKit kit,
  Widget child, {
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool forGolden = false,
}) async {
  await pumpScreen(
    tester,
    ProviderScope(overrides: await kit.overrides(), child: child),
    device: device,
    textScale: textScale,
    brightness: brightness,
    forGolden: forGolden,
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The discussion detail of [session] as `get_discussion` returns it: side
/// by side once revealed; sealed (only my own answers) while the partner
/// has [partnerAnswered] of them.
DiscussionDetail roundResultDetail(
  GameSession session,
  List<AnswerRecord> answers, {
  int? partnerAnswered,
}) {
  final open = partnerAnswered == null;
  Object? valueOf(String item, String user) => answers
      .where((a) => a.itemId == item && a.userId == user)
      .firstOrNull
      ?.value
      .toJson();
  final same = [
    for (final item in session.items)
      valueOf(item.id, TestSessions.me).toString() ==
          valueOf(item.id, TestSessions.partnerId).toString(),
  ].where((s) => s).length;
  return DiscussionDetail.fromJson({
    'id': session.id,
    'kind': 'game',
    'category': 'game',
    'game_type_id': session.gameTypeId,
    'title': const {'tr': 'Beni Ne Kadar Tanıyorsun?'},
    'total': session.items.length,
    'my_answered': session.items.length,
    'partner_answered': partnerAnswered ?? session.items.length,
    'revealed': open ? session.items.length : 0,
    'can_discuss': true,
    if (open) 'same': {'same': same, 'total': session.items.length},
    'items': [
      for (final item in session.items)
        {
          'id': item.id,
          'format': item.format.name,
          'mode': item.mode.name,
          'prompt': {'tr': item.prompt.resolve('tr')},
          'options': [
            for (final option in item.options)
              {
                'id': option.id,
                'label': {'tr': option.label.resolve('tr')},
              },
          ],
          'revealed': open,
          'mine': valueOf(item.id, TestSessions.me),
          if (open) 'partner': valueOf(item.id, TestSessions.partnerId),
        },
    ],
  });
}
