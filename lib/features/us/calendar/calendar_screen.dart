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
      appBar: AppBar(title: Text(wt(c, 'Takvimimiz', 'Our calendar'))),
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
                    title: wt(
                      c,
                      'Takvim yüklenemedi',
                      'Could not load calendar',
                    ),
                    message: wt(
                      c,
                      'Tekrar deneyebilirsin.',
                      'Please try again.',
                    ),
                    onRetry: () =>
                        ref.invalidate(coupleCalendarProvider(_request)),
                  )
                else if (async.isLoading)
                  const SkeletonBox(height: 360, radius: AtchaRadius.lgAll)
                else
                  Text(
                    wt(
                      c,
                      'Takvim için partnerinle bağlan.',
                      'Connect with your partner to see your calendar.',
                    ),
                  )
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
                                  Text(
                                    wt(
                                      c,
                                      '${data.streak} günlük seri',
                                      '${data.streak} day streak',
                                    ),
                                    style: c.type.title3.copyWith(color: c.ink),
                                  ),
                                  Text(
                                    wt(
                                      c,
                                      data.todayComplete
                                          ? 'Bugünün soruları tamamlandı'
                                          : data.streak > 0
                                          ? 'Seriniz sürüyor · bugün sırada'
                                          : 'Yeni bir seri başlayabilir',
                                      data.todayComplete
                                          ? 'Today’s questions completed'
                                          : data.streak > 0
                                          ? 'Streak continues · today awaits'
                                          : 'Start a new streak',
                                    ),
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
                              tooltip: wt(c, 'Önceki ay', 'Previous month'),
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
                              tooltip: wt(c, 'Sonraki ay', 'Next month'),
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
                                text: wt(
                                  c,
                                  'Günün soruları tamamlandı   · Etkinlik var',
                                  'Daily questions completed   · Activity',
                                ),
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
                      wt(
                        c,
                        'Bu gün henüz bir etkinlik yok.',
                        'No activities on this day yet.',
                      ),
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
                    child: Text(wt(c, 'Daha fazlası', 'Load more')),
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
    final en = Localizations.localeOf(c).languageCode == 'en';
    final names = en
        ? ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];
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
                            '${DateFormat.yMMMMd(en ? 'en' : 'tr').format(day)}${done ? wt(c, ', günün soruları tamamlandı', ', daily questions completed') : ''}',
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
      'answer' => wt(c, 'Birlikte cevapladık', 'Answered together'),
      'memory' => wt(c, 'Anı ekledik', 'Added a memory'),
      'guide' => wt(c, 'Yolculuk tamamlandı', 'Journey completed'),
      _ => wt(c, 'Oyun tamamlandı', 'Game completed'),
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
            TextButton(
              onPressed: onMore,
              child: Text(wt(c, 'Daha fazlası', 'Load more')),
            ),
        ],
      ),
      loading: () => const SkeletonBox(height: 60, radius: AtchaRadius.mdAll),
      error: (_, _) => TextButton(
        onPressed: () => ref.invalidate(coupleCalendarProvider(request)),
        child: Text(wt(c, 'Tekrar dene', 'Retry')),
      ),
    );
  }
}
