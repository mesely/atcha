import 'package:atcha/core/analytics/analytics.dart';

/// Records tracked events instead of sending them.
class RecordingAnalytics implements Analytics {
  final events = <(AnalyticsEvent, Map<AnalyticsProp, Object?>)>[];

  Iterable<AnalyticsEvent> get names => events.map((e) => e.$1);

  @override
  Future<void> track(
    AnalyticsEvent event, {
    Map<AnalyticsProp, Object?> props = const {},
  }) async => events.add((event, props));
}
