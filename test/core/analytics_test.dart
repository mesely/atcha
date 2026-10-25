import 'package:atcha/core/analytics/analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('sanitizeAnalyticsProps', () {
    test('maps keys to their wire names', () {
      expect(
        sanitizeAnalyticsProps({
          AnalyticsProp.gameType: 'prediction',
          AnalyticsProp.count: 5,
          AnalyticsProp.source: true,
        }),
        {'game_type': 'prediction', 'count': 5, 'source': true},
      );
    });

    test('drops non-scalar and null values', () {
      expect(
        sanitizeAnalyticsProps({
          AnalyticsProp.packId: null,
          AnalyticsProp.step: const ['a'],
          AnalyticsProp.format: const {'x': 1},
          AnalyticsProp.count: double.nan,
        }),
        isEmpty,
      );
    });

    test('enforces the 64-character JSON limit (quotes included)', () {
      final fits = 'a' * 62;
      final tooLong = 'a' * 63;
      expect(sanitizeAnalyticsProps({AnalyticsProp.packId: fits}), {
        'pack_id': fits,
      });
      expect(sanitizeAnalyticsProps({AnalyticsProp.packId: tooLong}), isEmpty);
    });

    test('allowed keys match the SQL whitelist exactly', () {
      expect(AnalyticsProp.values.map((p) => p.wire).toSet(), {
        'game_type',
        'pack_id',
        'source',
        'platform',
        'step',
        'format',
        'product_id',
        'count',
        // Round 4 (20261002001300_analytics.sql): catalog ids only.
        'guide_id',
        'presentation', 'category', 'slot',
        // 20261009000600_measurement.sql: ids, enums and buckets only.
        'question_id', 'channel', 'status', 'trigger', 'variant', 'widget',
        'kind', 'route', 'length_bucket', 'days_bucket', 'experiment',
      });
    });
  });

  test('event names match the SQL check constraint', () {
    expect(AnalyticsEvent.values.length, 73);
    expect(
      AnalyticsEvent.values.map((e) => e.wire),
      containsAll([
        // 1.0.9 (20261025005700_v109_core.sql): names only.
        'mood_set',
        'mood_replied',
        'talk_topic_marked',
        'talk_topic_done',
        'answer_note_added',
        'together_seen',
        'together_reveal',
        'deep_time_opened',
        'konus_pin_opened',
        'onboarding_started',
        'reveal_completed',
        'date_idea_saved',
        // Round 4 (20261002001300_analytics.sql).
        'guide_started',
        'guide_completed',
        'item_saved',
        'question_asked',
        'theme_opened',
        'insights_viewed',
      ]),
    );
    for (final e in AnalyticsEvent.values) {
      expect(e.wire, matches(RegExp(r'^[a-z_]+$')));
    }
  });

  group('SupabaseAnalytics', () {
    test('calls track with the wire name and sanitized props', () async {
      final calls = <(String, Map<String, Object?>)>[];
      await SupabaseAnalytics(
        (fn, params) async => calls.add((fn, params)),
      ).track(
        AnalyticsEvent.gameStarted,
        props: {AnalyticsProp.gameType: 'who', AnalyticsProp.step: const []},
      );
      expect(calls, hasLength(1));
      expect(calls.single.$1, 'track');
      expect(calls.single.$2, {
        'p_name': 'game_started',
        'p_props': {'game_type': 'who'},
      });
    });

    test('never throws, synchronously or asynchronously', () async {
      await expectLater(
        SupabaseAnalytics(
          (_, _) => throw const PostgrestException(message: 'down'),
        ).track(AnalyticsEvent.memoryCreated),
        completes,
      );
      await expectLater(
        SupabaseAnalytics((_, _) async => throw StateError('offline'))
            .track(AnalyticsEvent.memoryCreated),
        completes,
      );
    });
  });
}
