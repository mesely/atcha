import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';
import '../weekly/weekly_screen.dart';
import 'calendar_data.dart';

/// "Takvimimiz": the days you answered together, month by month, and what
/// you did on the day you touch. A paper holds the month; the day's things
/// follow as rows.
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
    final at = c.at;
    return AtPage(
      title: c.l10n.calendarOurCalendar,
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
      children: [
        if (data == null)
          if (async.hasError)
            ErrorState(
              title: c.l10n.calendarCouldNotLoadCalendar,
              message: c.l10n.calendarPleaseTryAgain,
              onRetry: () => ref.invalidate(coupleCalendarProvider(_request)),
            )
          else if (async.isLoading)
            const SkeletonBox(height: 360, radius: AtchaRadius.lgAll)
          else
            Text(
              c.l10n.calendarConnectWithPartnerSee,
              style: AtType.body.copyWith(color: at.ivory),
            )
        else ...[
          _MonthPaper(
            data: data,
            onSelect: _select,
            onDay: (day) => _select(data.month, day),
          ),
          const SizedBox(height: 26),
          Semantics(
            header: true,
            child: Text(
              DateFormat.MMMMEEEEd(locale).format(data.selected),
              style: AtType.section.copyWith(color: at.ivory),
            ),
          ),
          const SizedBox(height: 4),
          if (data.entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                c.l10n.calendarNoActivitiesOnThis,
                style: AtType.body.copyWith(color: at.ivory2),
              ),
            ),
          for (final (i, entry) in data.entries.indexed)
            _Event(entry, last: i == data.entries.length - 1 && _pages == 1),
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
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: AtButton(
                  label: c.l10n.calendarLoadMore,
                  kind: AtButtonKind.ghost,
                  small: true,
                  expand: false,
                  onPressed: () => setState(() => _pages++),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// The month on paper: the rhythm's name, the month and its two arrows, the
/// grid of days and a line saying what the marks mean.
class _MonthPaper extends StatelessWidget {
  const _MonthPaper({
    required this.data,
    required this.onSelect,
    required this.onDay,
  });

  final CoupleCalendar data;
  final void Function(DateTime month, DateTime day) onSelect;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext c) {
    final at = c.at;
    final locale = Localizations.localeOf(c).languageCode;
    final first = data.month.year == 1940 && data.month.month == 1;
    final last =
        data.month.year == data.today.year &&
        data.month.month == data.today.month;
    final hue = at.hue(AtHue.nar);
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      tapes: const [AtTapeSpec(AtHue.nar, left: 24, tilt: -4)],
      over: const [
        Positioned(
          right: -6,
          top: -22,
          child: AtSticker(
            tilt: 8,
            child: AtObject('star', AtHue.nar, size: 54),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 44, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // No "Ritminiz: 0 gün": a rhythm is named only once there
                // is one.
                if (data.streak > 0)
                  Text.rich(
                    atRich(
                      c.l10n.calBoardStreak(data.streak),
                      AtType.h3.copyWith(color: at.ink),
                    ),
                  )
                else
                  Text(
                    c.l10n.usOurCalendar,
                    style: AtType.h3.copyWith(color: at.ink),
                  ),
                const SizedBox(height: 4),
                Text(
                  data.todayComplete
                      ? c.l10n.calendarTodayDone
                      : data.streak > 0
                      ? c.l10n.calendarRhythmContinues
                      : c.l10n.calendarRhythmStart,
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _PaperArrow(
                icon: AtIcons.back,
                label: c.l10n.calendarPreviousMonth,
                onPressed: first
                    ? null
                    : () {
                        final prev = DateTime(
                          data.month.year,
                          data.month.month - 1,
                        );
                        onSelect(prev, prev);
                      },
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(data.month),
                  textAlign: TextAlign.center,
                  style: AtType.lead.copyWith(color: at.ink),
                ),
              ),
              _PaperArrow(
                icon: AtIcons.forward,
                label: c.l10n.calendarNextMonth,
                onPressed: last
                    ? null
                    : () {
                        final next = DateTime(
                          data.month.year,
                          data.month.month + 1,
                        );
                        onSelect(next, next);
                      },
              ),
            ],
          ),
          const SizedBox(height: 6),
          _MonthGrid(data: data, onDay: onDay),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _Blob(color: hue.ink, size: 11),
                  ),
                ),
                TextSpan(text: c.l10n.calendarDailyQuestionsCompletedActivity),
              ],
            ),
            style: AtType.cap.copyWith(color: at.ink2),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// A month arrow on paper: a round button in ink (the canvas one is ivory).
class _PaperArrow extends StatelessWidget {
  const _PaperArrow({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext c) {
    final at = c.at;
    return Opacity(
      opacity: onPressed == null ? .35 : 1,
      child: AtchaPressable(
        onPressed: onPressed,
        semanticLabel: label,
        borderRadius: BorderRadius.circular(22),
        minSize: const Size(44, 44),
        builder: (context, state) => Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: at.ink.withValues(alpha: .06),
            border: Border.all(
              color: at.ink.withValues(alpha: .14),
              width: 1.2,
            ),
          ),
          child: Center(child: AtIcon(icon, size: 22, color: at.ink)),
        ),
      ),
    );
  }
}

/// The hand-cut blob that marks a day you answered together.
class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: SvgPicture.asset(
      'assets/atcha/icons/blob_a.svg',
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    ),
  );
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.data, required this.onDay});
  final CoupleCalendar data;
  final ValueChanged<DateTime> onDay;
  @override
  Widget build(BuildContext c) {
    final at = c.at;
    final hue = at.hue(AtHue.nar);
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
                    style: AtType.cap.copyWith(color: at.ink2),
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
                      final isToday = key == calendarDate(data.today);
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
                            color: selected ? hue.paper : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: selected
                                ? Border.all(
                                    color: hue.ink.withValues(alpha: .9),
                                    width: 1.4,
                                  )
                                : isToday
                                ? Border.all(
                                    color: at.ink3.withValues(alpha: .9),
                                    width: 1.2,
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$n',
                                style: AtType.small.copyWith(
                                  color: future
                                      ? at.ink3.withValues(alpha: .6)
                                      : at.ink,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              SizedBox(
                                height: 12,
                                child: done
                                    ? Center(
                                        child: _Blob(
                                          key: ValueKey('completed-$key'),
                                          color: hue.ink,
                                          size: 10,
                                        ),
                                      )
                                    : data.days.containsKey(key)
                                    ? Center(
                                        child: Container(
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: at.ink2,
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
  const _Event(this.entry, {this.last = false});
  final Map<String, dynamic> entry;
  final bool last;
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
    final (icon, hue) = switch (type) {
      'memory' => (AtIcons.camera, AtHue.kraft),
      'answer' => (AtIcons.quote, AtHue.rose),
      'guide' => (AtIcons.map, AtHue.cini),
      _ => (AtIcons.puzzle, AtHue.coral),
    };
    return AtRow(
      hue: hue,
      icon: icon,
      title: title,
      meta: label,
      divider: !last,
      onPressed: () => c.push(
        type == 'memory'
            ? Routes.memory('${entry['id']}')
            : Routes.discussion('${data['activity_id']}'),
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
      data: (data) {
        final entries = data?.entries ?? <Map<String, dynamic>>[];
        final more = last && data?.hasMore == true;
        return Column(
          children: [
            for (final (i, entry) in entries.indexed)
              _Event(entry, last: i == entries.length - 1 && !more),
            if (more)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AtButton(
                  label: c.l10n.calendarLoadMore,
                  kind: AtButtonKind.ghost,
                  small: true,
                  expand: false,
                  onPressed: onMore,
                ),
              ),
          ],
        );
      },
      loading: () => const SkeletonBox(height: 60, radius: AtchaRadius.mdAll),
      error: (_, _) => Center(
        child: AtLink(
          c.l10n.calendarRetry,
          onPressed: () => ref.invalidate(coupleCalendarProvider(request)),
        ),
      ),
    );
  }
}
