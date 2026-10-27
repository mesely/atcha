import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../weekly/weekly_screen.dart';
import 'calendar_data.dart';

class CoupleCalendarScreen extends ConsumerStatefulWidget {
  const CoupleCalendarScreen({super.key});
  @override
  ConsumerState<CoupleCalendarScreen> createState() => _CalendarState();
}

class _CalendarState extends ConsumerState<CoupleCalendarScreen> {
  String? _month, _day;
  int _pages = 1;
  CalendarRequest get _request => (month: _month, day: _day, offset: 0);
  void _select(DateTime month, DateTime day) => setState(() {
    _month = calendarDate(month);
    _day = calendarDate(day);
    _pages = 1;
  });
  @override
  Widget build(BuildContext c) {
    final async = ref.watch(coupleCalendarProvider(_request));
    final data = async.value;
    final locale = Localizations.localeOf(c).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(c.l10n.calendarOurCalendar)),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() => _pages = 1);
            try {
              final refreshed = await ref.refresh(
                coupleCalendarProvider(_request).future,
              );
              if (refreshed == null) return;
            } catch (_) {
              // The provider renders the retry state; finish the pull gesture.
            }
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (data == null)
                if (async.hasError)
                  ErrorState(
                    title: c.l10n.calendarCouldNotLoadCalendar,
                    message: c.l10n.calendarPleaseTryAgain,
                    onRetry: () =>
                        ref.invalidate(coupleCalendarProvider(_request)),
                  )
                else if (async.isLoading)
                  const SkeletonBox(height: 360, radius: AtchaRadius.lgAll)
                else
                  Text(c.l10n.calendarConnectWithPartnerSee)
              else ...[
                PaperCard(
                  child: Builder(
                    builder: (c) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const CatalogArt(
                              CatalogVisual.calendar,
                              width: 54,
                              maxHeight: 54,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // No "Ritminiz: 0 gün": a rhythm is named only
                                  // once there is one.
                                  Text(
                                    data.streak > 0
                                        ? c.l10n.calendarDayStreak(data.streak)
                                        : c.l10n.usOurCalendar,
                                    style: c.type.title3.copyWith(color: c.ink),
                                  ),
                                  Text(
                                    data.todayComplete
                                        ? c.l10n.calendarTodayDone
                                        : data.streak > 0
                                        ? c.l10n.calendarRhythmContinues
                                        : c.l10n.calendarRhythmStart,
                                    style: c.type.caption.copyWith(
                                      color: c.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            IconButton(
                              color: c.ink,
                              disabledColor: c.inkSecondary.withValues(
                                alpha: .35,
                              ),
                              tooltip: c.l10n.calendarPreviousMonth,
                              onPressed:
                                  data.month.year == 1940 &&
                                      data.month.month == 1
                                  ? null
                                  : () => _select(
                                      DateTime(
                                        data.month.year,
                                        data.month.month - 1,
                                      ),
                                      DateTime(
                                        data.month.year,
                                        data.month.month - 1,
                                      ),
                                    ),
                              icon: const Icon(AtchaIcons.back),
                            ),
                            Expanded(
                              child: Text(
                                DateFormat.yMMMM(locale).format(data.month),
                                textAlign: TextAlign.center,
                                style: c.type.headline.copyWith(color: c.ink),
                              ),
                            ),
                            IconButton(
                              color: c.ink,
                              disabledColor: c.inkSecondary.withValues(
                                alpha: .35,
                              ),
                              tooltip: c.l10n.calendarNextMonth,
                              onPressed:
                                  data.month.year == data.today.year &&
                                      data.month.month == data.today.month
                                  ? null
                                  : () {
                                      final next = DateTime(
                                        data.month.year,
                                        data.month.month + 1,
                                      );
                                      _select(next, next);
                                    },
                              icon: const Icon(AtchaIcons.forward),
                            ),
                          ],
                        ),
                        _MonthGrid(
                          data: data,
                          onDay: (day) => _select(data.month, day),
                        ),
                        const SizedBox(height: 10),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '● ',
                                style: TextStyle(color: c.colors.roseDeep),
                              ),
                              TextSpan(
                                text: c
                                    .l10n
                                    .calendarDailyQuestionsCompletedActivity,
                              ),
                            ],
                          ),
                          style: c.type.caption.copyWith(color: c.inkSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  DateFormat.MMMMEEEEd(locale).format(data.selected),
                  style: c.type.title3.copyWith(color: c.colors.textPrimary),
                ),
                const SizedBox(height: 12),
                if (data.entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      c.l10n.calendarNoActivitiesOnThis,
                      style: c.type.body.copyWith(
                        color: c.colors.textSecondary,
                      ),
                    ),
                  ),
                for (final entry in data.entries) _Event(entry),
                for (var page = 1; page < _pages; page++)
                  _CalendarPage(
                    request: (
                      month: calendarDate(data.month),
                      day: calendarDate(data.selected),
                      offset: page * 100,
                    ),
                    last: page == _pages - 1,
                    onMore: () => setState(() => _pages++),
                  ),
                if (_pages == 1 && data.hasMore)
                  TextButton(
                    onPressed: () => setState(() => _pages++),
                    child: Text(c.l10n.calendarLoadMore),
                  ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.data, required this.onDay});
  final CoupleCalendar data;
  final ValueChanged<DateTime> onDay;
  @override
  Widget build(BuildContext c) {
    final doneColor = c.colors.roseDeep;
    final length = DateTime(data.month.year, data.month.month + 1, 0).day;
    final start = data.month.weekday - 1;
    final rows = ((start + length) / 7).ceil();
    // Narrow weekday names in the app language, Monday first.
    final weekday = DateFormat('EEEEE', Localizations.localeOf(c).toString());
    final names = [
      for (var i = 0; i < 7; i++) weekday.format(DateTime(2024, 1, 1 + i)),
    ];
    return Column(
      children: [
        Row(
          children: [
            for (final name in names)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: c.type.caption.copyWith(color: c.inkSecondary),
                  ),
                ),
              ),
          ],
        ),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: Builder(
                    builder: (c) {
                      final n = row * 7 + col - start + 1;
                      if (n < 1 || n > length) {
                        return const SizedBox(height: 48);
                      }
                      final day = DateTime(
                        data.month.year,
                        data.month.month,
                        n,
                      );
                      final key = calendarDate(day);
                      final done = data.completed.contains(key);
                      final selected = key == calendarDate(data.selected);
                      final future = day.isAfter(data.today);
                      return AtchaPressable(
                        onPressed: future ? null : () => onDay(day),
                        selected: selected,
                        semanticLabel:
                            '${DateFormat.yMMMMd(Localizations.localeOf(c).toString()).format(day)}${done ? c.l10n.calendarDailyQuestionsCompleted : ''}',
                        builder: (c, state) => Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: selected
                                ? c.colors.roseDeep.withValues(alpha: .16)
                                : Colors.transparent,
                            borderRadius: AtchaRadius.smAll,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$n',
                                style: c.type.subhead.copyWith(
                                  color: future
                                      ? c.inkSecondary.withValues(alpha: .4)
                                      : c.ink,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              SizedBox(
                                height: 12,
                                child: done
                                    ? Center(
                                        child: Container(
                                          key: ValueKey('completed-$key'),
                                          width: 9,
                                          height: 9,
                                          decoration: BoxDecoration(
                                            color: doneColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : data.days.containsKey(key)
                                    ? Center(
                                        child: Container(
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: c.inkSecondary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Event extends StatelessWidget {
  const _Event(this.entry);
  final Map<String, dynamic> entry;
  @override
  Widget build(BuildContext c) {
    final data = (entry['data'] as Map).cast<String, dynamic>();
    final type = entry['type'];
    final title = type == 'answer'
        ? weekTitle(c, data['prompt'])
        : type == 'memory'
        ? '${data['title']}'
        : weekTitle(c, data['title']);
    final label = switch (type) {
      'answer' => c.l10n.calendarAnsweredTogether,
      'memory' => c.l10n.calendarAddedMemory,
      'guide' => c.l10n.calendarJourneyCompleted,
      _ => c.l10n.calendarGameCompleted,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassSurface(
        child: AtchaPressable(
          semanticLabel: '$label. $title',
          onPressed: () => c.push(
            type == 'memory'
                ? Routes.memory('${entry['id']}')
                : Routes.discussion('${data['activity_id']}'),
          ),
          builder: (c, state) => Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  type == 'memory'
                      ? AtchaIcons.camera
                      : type == 'answer'
                      ? AtchaIcons.quote
                      : AtchaIcons.play,
                  size: 20,
                  color: c.colors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: c.type.caption.copyWith(
                          color: c.colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: c.type.headline.copyWith(
                          color: c.colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(AtchaIcons.forward, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarPage extends ConsumerWidget {
  const _CalendarPage({
    required this.request,
    required this.last,
    required this.onMore,
  });
  final CalendarRequest request;
  final bool last;
  final VoidCallback onMore;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final async = ref.watch(coupleCalendarProvider(request));
    return async.when(
      data: (data) => Column(
        children: [
          for (final entry in data?.entries ?? <Map<String, dynamic>>[])
            _Event(entry),
          if (last && data?.hasMore == true)
            TextButton(onPressed: onMore, child: Text(c.l10n.calendarLoadMore)),
        ],
      ),
      loading: () => const SkeletonBox(height: 60, radius: AtchaRadius.mdAll),
      error: (_, _) => TextButton(
        onPressed: () => ref.invalidate(coupleCalendarProvider(request)),
        child: Text(c.l10n.calendarRetry),
      ),
    );
  }
}
