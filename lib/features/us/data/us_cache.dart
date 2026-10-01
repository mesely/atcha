import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';
import '../domain/month_insights.dart';
import '../domain/timeline_entry.dart';
import '../domain/us_catalog.dart';

/// The last good first page of the timeline (and the month's insights) per
/// user, so Biz opens with content offline. Only the first page is kept:
/// older pages are cheap to refetch and the cache stays small.
class UsCache {
  UsCache(this._prefs);

  final SharedPreferences _prefs;

  static String _timelineKey(String userId) => 'us.timeline.v1.$userId';
  static String _insightsKey(String userId) => 'us.insights.v1.$userId';
  static const _catalogKey = 'us.catalog.v1';

  Future<void> saveFirstPage(String userId, List<TimelineEntry> page) =>
      _prefs.setString(
        _timelineKey(userId),
        jsonEncode([for (final e in page) e.raw]),
      );

  List<TimelineEntry>? firstPage(String userId) {
    final json = _read(_timelineKey(userId));
    return json is List ? parseTimelinePage(json) : null;
  }

  Future<void> saveInsights(String userId, MonthInsights insights) =>
      _prefs.setString(_insightsKey(userId), jsonEncode(insights.raw));

  /// The cached insights, only if they cover [month].
  MonthInsights? insights(String userId, DateTime month) {
    final json = _read(_insightsKey(userId));
    if (json is! Map) return null;
    final insights = MonthInsights.fromJson(json.cast<String, Object?>());
    return insights.month.year == month.year &&
            insights.month.month == month.month
        ? insights
        : null;
  }

  Future<void> saveCatalog(UsCatalog catalog) =>
      _prefs.setString(_catalogKey, jsonEncode(catalog.toJson()));

  UsCatalog? catalog() {
    final json = _read(_catalogKey);
    return json is Map
        ? UsCatalog.fromJson(json.cast<String, Object?>())
        : null;
  }

  /// Forgets everything cached for [userId] (sign-out, unlink).
  Future<void> clear(String userId) async {
    await _prefs.remove(_timelineKey(userId));
    await _prefs.remove(_insightsKey(userId));
  }

  Object? _read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }
}

final usCacheProvider = Provider<UsCache>(
  (ref) => UsCache(ref.watch(sharedPreferencesProvider)),
);
