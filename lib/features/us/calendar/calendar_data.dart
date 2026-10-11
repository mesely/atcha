import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../weekly/weekly_data.dart';

String calendarDate(DateTime day) => day.toIso8601String().substring(0, 10);
typedef CalendarRequest = ({String? month, String? day, int offset});

class CoupleCalendar {
  CoupleCalendar(Map<String, dynamic> data)
    : today = DateTime.parse(data['today'] as String),
      month = DateTime.parse(data['month'] as String),
      selected = DateTime.parse(data['selected'] as String),
      streak = weekInt(data, 'streak'),
      todayComplete = data['today_complete'] == true,
      completed = {for (final day in data['completed'] as List? ?? []) '$day'},
      days = {
        for (final row in weekRows(data['days']))
          '${row['day']}': weekInt(row, 'count'),
      },
      entries = weekRows(data['entries']),
      hasMore = data['has_more'] == true;
  final DateTime today, month, selected;
  final int streak;
  final bool todayComplete, hasMore;
  final Set<String> completed;
  final Map<String, int> days;
  final List<Map<String, dynamic>> entries;
}

final coupleCalendarProvider = FutureProvider.autoDispose
    .family<CoupleCalendar?, CalendarRequest>((ref, q) async {
      if (ref.watch(sessionProvider.select((s) => s.value?.isConnected)) !=
          true) {
        return null;
      }
      for (final topic in [
        PulseTopic.today,
        PulseTopic.sessions,
        PulseTopic.memories,
      ]) {
        ref.watch(pulseProvider(topic));
      }
      final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      final data = await ref
          .read(supabaseClientProvider)
          .rpc(
            'couple_calendar',
            params: {'p_month': q.month, 'p_day': q.day, 'p_offset': q.offset},
          )
          .timeout(const Duration(seconds: 20));
      return CoupleCalendar((data as Map).cast<String, dynamic>());
    }, retry: (_, _) => null);
