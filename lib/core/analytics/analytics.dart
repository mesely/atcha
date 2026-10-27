import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../supabase/supabase_providers.dart';

/// Product events. Mirrors the `analytics_events.name` check constraint
/// (`supabase/migrations/20261009000600_measurement.sql`); anything else is
/// dropped server-side, so it can't be expressed here.
enum AnalyticsEvent {
  onboardingStarted('onboarding_started'),
  onboardingCompleted('onboarding_completed'),
  partnerInviteCreated('partner_invite_created'),
  partnerInviteShared('partner_invite_shared'),
  partnerConnected('partner_connected'),
  dailyActivityOpened('daily_activity_opened'),
  activityAnswered('activity_answered'),
  revealCompleted('reveal_completed'),
  reactionAdded('reaction_added'),
  gameStarted('game_started'),
  gameCompleted('game_completed'),
  memoryCreated('memory_created'),
  premiumViewed('premium_viewed'),
  purchaseStarted('purchase_started'),
  purchaseCompleted('purchase_completed'),
  purchaseCancelled('purchase_cancelled'),
  purchaseRestored('purchase_restored'),
  notificationOpened('notification_opened'),
  dateIdeaSaved('date_idea_saved'),
  guideStarted('guide_started'),
  guideCompleted('guide_completed'),
  itemSaved('item_saved'),
  questionAsked('question_asked'),
  themeOpened('theme_opened'),
  insightsViewed('insights_viewed'),
  todayQuestionOpened('today_question_opened'),
  todayQuestionAnswered('today_question_answered'),
  todayQuizOpened('today_quiz_opened'),
  todayQuizCompleted('today_quiz_completed'),
  todayGameOpened('today_game_opened'),
  todayGameCompleted('today_game_completed'),
  exploreActivityOpened('explore_activity_opened'),
  discussionMessageSent('discussion_message_sent'),
  reactionRemoved('reaction_removed'),
  timelineOpened('timeline_opened'),
  roundItemAnswered('round_item_answered'),
  roundItemSkipped('round_item_skipped'),
  roundCompleted('round_completed'),
  memoryCommentSent('memory_comment_sent'),
  discussOpened('discuss_opened'),

  // 1.0.2 final (20261009000600_measurement.sql).
  starterQuestionViewed('starter_question_viewed'),
  starterAnswerSubmitted('starter_answer_submitted'),
  inviteLinkOpened('invite_link_opened'),
  firstOpenWithInvite('first_open_with_invite'),
  waitingRoomViewed('waiting_room_viewed'),
  notificationPermissionPrompted('notification_permission_prompted'),
  notificationPermissionResult('notification_permission_result'),
  deepLinkLanded('deep_link_landed'),
  widgetAdded('widget_added'),
  widgetTapped('widget_tapped'),
  rhythmDayCompleted('rhythm_day_completed'),
  rhythmRepaired('rhythm_repaired'),
  rhythmPaused('rhythm_paused'),
  questionSkipped('question_skipped'),
  contentNotForUs('content_not_for_us'),
  whyThisQuestionOpened('why_this_question_opened'),
  safetyScreenOpened('safety_screen_opened'),
  paywallViewed('paywall_viewed'),
  trialStarted('trial_started'),
  shareCardCreated('share_card_created'),
  shareCardShared('share_card_shared'),
  unpairCompleted('unpair_completed'),
  contentReported('content_reported'),
  partnerBlocked('partner_blocked'),

  // 1.0.9 (20261025005700_v109_core.sql). Names only: no state, note or
  // topic content ever travels with them.
  talkTopicMarked('talk_topic_marked'),
  talkTopicDone('talk_topic_done'),
  // 1.1 (20261028003100_v110_talk_analytics.sql): a free "Konuşalım mı?".
  talkTopicCreated('talk_topic_created'),
  answerNoteAdded('answer_note_added'),
  togetherSeen('together_seen'),
  togetherReveal('together_reveal'),
  deepTimeOpened('deep_time_opened'),
  konusPinOpened('konus_pin_opened');

  const AnalyticsEvent(this.wire);

  final String wire;
}

/// The only property keys `track` keeps. None of them can carry content
/// (answers, names, notes): rule 6 of the architecture.
enum AnalyticsProp {
  gameType('game_type'),
  packId('pack_id'),
  source('source'),
  platform('platform'),
  step('step'),
  format('format'),
  productId('product_id'),
  count('count'),

  /// A guide's catalog id (`g_…`), never anything the couple wrote.
  guideId('guide_id'),

  /// A daily item's format (`check_in`, `would_you_rather`, …).
  presentation('presentation'),

  /// The product category: `question`, `quiz` or `game`.
  category('category'),

  /// Today's block: `question`, `quiz` or `game`.
  slot('slot'),

  /// A catalog question id (`d_…`, `k_…`), never an answer.
  questionId('question_id'),

  /// Where an invite or card went: `whatsapp`, `share_sheet`, `copy`.
  channel('channel'),

  /// A state bucket (`granted`, `denied`, `answered`, `open`).
  status('status'),

  /// What opened a paywall or prompt.
  trigger('trigger'),

  /// An experiment arm.
  variant('variant'),

  /// A widget size or kind.
  widget('widget'),

  /// A notification or card kind.
  kind('kind'),

  /// A route pattern, never ids with content.
  route('route'),

  /// An answer length bucket, never the text.
  lengthBucket('length_bucket'),

  /// A day-count bucket.
  daysBucket('days_bucket'),

  /// An experiment name.
  experiment('experiment');

  const AnalyticsProp(this.wire);

  final String wire;
}

/// Values the server accepts: strings, numbers, booleans whose JSON text is
/// at most 64 characters.
const int analyticsMaxValueLength = 64;

/// Keeps only scalar values within the server's length limit and converts
/// keys to their wire names. Exposed for tests.
Map<String, Object> sanitizeAnalyticsProps(Map<AnalyticsProp, Object?> props) {
  final clean = <String, Object>{};
  for (final MapEntry(:key, :value) in props.entries) {
    final jsonLength = switch (value) {
      // JSON text of a string includes its quotes.
      final String s => s.length + 2,
      final num n when n.isFinite => n.toString().length,
      final bool b => b.toString().length,
      _ => null,
    };
    if (jsonLength != null && jsonLength <= analyticsMaxValueLength) {
      clean[key.wire] = value!;
    }
  }
  return clean;
}

/// First-party, content-free product analytics.
abstract interface class Analytics {
  /// Records [event]. Never throws and never blocks the user's action.
  Future<void> track(
    AnalyticsEvent event, {
    Map<AnalyticsProp, Object?> props = const {},
  });
}

/// Sends events through the `track` RPC.
class SupabaseAnalytics implements Analytics {
  SupabaseAnalytics(this._rpc);

  final RpcInvoker _rpc;

  @override
  Future<void> track(
    AnalyticsEvent event, {
    Map<AnalyticsProp, Object?> props = const {},
  }) async {
    try {
      await _rpc('track', {
        'p_name': event.wire,
        'p_props': sanitizeAnalyticsProps(props),
      });
    } on Object {
      // Analytics must never surface an error or fail the action it observes.
    }
  }
}

final analyticsProvider = Provider<Analytics>(
  (ref) => SupabaseAnalytics(ref.watch(rpcInvokerProvider)),
);
