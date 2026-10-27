import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/explore_header.dart';
import '../../play/presentation/hub/paper_bits.dart';
import '../../session/presentation/session_controller.dart';
import '../data/important_dates_repository.dart';
import '../domain/important_date.dart';
import 'important_dates/date_widgets.dart';
import 'important_dates/important_date_sheet.dart';
import 'widgets/date_bits.dart';

export 'important_dates/date_widgets.dart'
    show dateKindIcon, dateKindLabel, distanceText;
export 'important_dates/important_date_sheet.dart' show ImportantDateSheet;

/// The couple's important dates, re-read when the couple changes.
final importantDatesProvider = FutureProvider.autoDispose<List<ImportantDate>>((
  ref,
) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(importantDatesRepositoryProvider).fetch();
});

/// Days that matter, made to feel like it: the next one as a countdown on
/// taped paper, your own anniversary on felt, then this month, later and the
/// one-off days that have passed (quieter). Distances are a horizon
/// ("3 hafta sonra"), never a countdown to the hour.
class ImportantDatesScreen extends ConsumerStatefulWidget {
  const ImportantDatesScreen({super.key, this.focus});

  /// A date to point at (a notification about that day): it greets you
  /// with the same pop as a newly added one. Unknown ids show the list.
  final String? focus;

  @override
  ConsumerState<ImportantDatesScreen> createState() =>
      _ImportantDatesScreenState();
}

class _ImportantDatesScreenState extends ConsumerState<ImportantDatesScreen> {
  /// Dates added by the last sheet, to welcome them with a pop.
  Set<String> _fresh = const {};
  bool _focused = false;

  Future<void> _openEditor([ImportantDate? existing]) async {
    final container = ProviderScope.containerOf(context);
    final before = {
      for (final d
          in ref.read(importantDatesProvider).value ?? const <ImportantDate>[])
        d.id,
    };
    final changed = await showPaperSheet<bool>(
      context,
      // The sheet's route sits above wherever the scope was placed.
      builder: (_) => UncontrolledProviderScope(
        container: container,
        child: ImportantDateSheet(existing: existing),
      ),
    );
    if (changed != true || !mounted) return;
    ref.invalidate(importantDatesProvider);
    final after = await ref
        .read(importantDatesProvider.future)
        .catchError((Object _) => const <ImportantDate>[]);
    if (!mounted) return;
    final fresh = {
      for (final d in after)
        if (!before.contains(d.id)) d.id,
    };
    if (fresh.isNotEmpty) unawaited(AtchaHaptics.success());
    setState(() => _fresh = fresh);
  }

  void _openSettings() => context.push(Routes.settings);

  Widget _welcome(String? id, Widget child) =>
      id != null && _fresh.contains(id) ? child.atchaPop() : child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(importantDatesProvider);
    final session = ref.watch(sessionProvider).value;
    final today = ref.watch(clockProvider)();
    final start = session?.couple?.relationshipStart;
    final dates = async.value;
    final focus = widget.focus;
    if (!_focused && focus != null && dates != null) {
      _focused = true;
      if (dates.any((d) => d.id == focus)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _fresh = {focus});
        });
      }
    }

    final List<Widget> content;
    if (dates == null && async.hasError && !async.isLoading) {
      content = [
        ErrorState(
          title: l10n.datesLoadErrorTitle,
          message: mapError(async.error!).message(l10n),
          onRetry: () => ref.invalidate(importantDatesProvider),
        ),
      ];
    } else if (dates == null) {
      content = const [_DatesSkeleton()];
    } else {
      final plan = planImportantDates(
        dates,
        today,
        relationshipStart: start,
        anniversaryTitle: l10n.datesStoryAnniversary,
      );
      content = _sections(context, plan, dates.isEmpty, start);
    }

    return AtPage(
      title: l10n.datesTitle,
      onRefresh: () async {
        ref.invalidate(importantDatesProvider);
        await ref
            .read(importantDatesProvider.future)
            .catchError((Object _) => <ImportantDate>[]);
      },
      bottom: AtButton(
        label: l10n.datesAdd,
        icon: AtIcons.plus,
        onPressed: _openEditor,
      ),
      children: content,
    );
  }

  List<Widget> _sections(
    BuildContext context,
    ImportantDatesPlan plan,
    bool empty,
    DateTime? start,
  ) {
    final l10n = context.l10n;
    Widget row(UpcomingDay u) => _welcome(
      u.date?.id,
      DateRow(
        key: ValueKey(u.date?.id),
        title: u.title,
        date: u.next,
        kind: u.kind,
        distance: distanceText(l10n, Distance.of(u.days)),
        recurring: u.recurring,
        soon: u.days <= 7,
        years: u.years,
        onPressed: () => _openEditor(u.date),
      ),
    );
    final hero = plan.hero;
    return [
      if (hero != null) ...[
        // Room for the tape and the object leaning off the paper.
        const SizedBox(height: 22),
        _welcome(
          hero.date?.id,
          CountdownHero(
            day: hero,
            onPressed: hero.isRelationship
                ? _openSettings
                : () => _openEditor(hero.date),
          ),
        ).atchaEntrance(),
        const SizedBox(height: 14),
      ],
      if (plan.anniversary case final a?) ...[
        const SizedBox(height: 12),
        AnniversaryRow(
          day: a,
          since: start!,
          onPressed: _openSettings,
        ).atchaEntrance(index: 1),
        const SizedBox(height: 6),
      ],
      if (empty) const SizedBox(height: 12),
      if (empty)
        DateEmptyNote(
          object: 'balloons',
          hue: AtHue.nar,
          title: l10n.datesEmptyTitle,
          message: l10n.datesEmptyMessage,
        ).atchaEntrance(index: 1),
      if (plan.thisMonth.isNotEmpty) ...[
        ExploreSectionHeader(l10n.datesThisMonth),
        ...plan.thisMonth.map(row),
      ],
      if (plan.later.isNotEmpty) ...[
        ExploreSectionHeader(l10n.datesLater),
        ...plan.later.map(row),
      ],
      if (plan.past.isNotEmpty) ...[
        ExploreSectionHeader(l10n.datesPastSection),
        for (final d in plan.past)
          DateRow(
            key: ValueKey(d.id),
            title: d.title,
            date: d.date,
            kind: d.kind,
            distance: l10n.datesPast,
            recurring: false,
            past: true,
            onPressed: () => _openEditor(d),
          ),
      ],
    ];
  }
}

class _DatesSkeleton extends StatelessWidget {
  const _DatesSkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        const SkeletonBox(
          height: 250,
          radius: BorderRadius.all(Radius.circular(22)),
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < 3; i++) ...[
          const Row(
            children: [
              SkeletonBox(
                width: 52,
                height: 58,
                radius: BorderRadius.all(Radius.circular(14)),
              ),
              SizedBox(width: 14),
              Expanded(child: SkeletonBox(height: 18)),
            ],
          ),
          const SizedBox(height: 18),
        ],
      ],
    ),
  );
}
