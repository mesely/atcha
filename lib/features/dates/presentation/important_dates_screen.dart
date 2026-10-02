import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/session_controller.dart';
import '../data/important_dates_repository.dart';
import '../domain/important_date.dart';

/// The couple's important dates, re-read when the couple changes.
final importantDatesProvider = FutureProvider.autoDispose<List<ImportantDate>>((
  ref,
) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(importantDatesRepositoryProvider).fetch();
});

String distanceText(AppLocalizations l10n, Distance d) => switch (d) {
  DistanceToday() => l10n.datesToday,
  DistanceTomorrow() => l10n.datesTomorrow,
  DistanceDays(:final count) => l10n.datesInDays(count),
  DistanceWeeks(:final count) => l10n.datesInWeeks(count),
  DistanceMonths(:final count) => l10n.datesInMonths(count),
};

String dateKindLabel(AppLocalizations l10n, DateKind k) => switch (k) {
  DateKind.anniversary => l10n.datesKindAnniversary,
  DateKind.birthday => l10n.datesKindBirthday,
  DateKind.custom => l10n.datesKindCustom,
};

IconData dateKindIcon(DateKind k) => switch (k) {
  DateKind.anniversary => AtchaIcons.anniversary,
  DateKind.birthday => AtchaIcons.birthday,
  DateKind.custom => AtchaIcons.calendar,
};

/// Anniversaries, birthdays and special days, soonest first. Distances are
/// a horizon ("3 hafta sonra"), never a countdown.
class ImportantDatesScreen extends ConsumerWidget {
  const ImportantDatesScreen({super.key});

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, [
    ImportantDate? existing,
  ]) async {
    final container = ProviderScope.containerOf(context);
    final changed = await showAtchaBottomSheet<bool>(
      context,
      title: existing == null
          ? context.l10n.datesSheetNew
          : context.l10n.datesSheetEdit,
      // The sheet's route sits above wherever the scope was placed.
      builder: (_) => UncontrolledProviderScope(
        container: container,
        child: ImportantDateSheet(existing: existing),
      ),
    );
    if (changed == true) ref.invalidate(importantDatesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(importantDatesProvider);
    final session = ref.watch(sessionProvider).value;
    final today = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final start = session?.couple?.relationshipStart;
    final dates = async.value;

    String when(DateTime date, bool recurring) => [
      recurring
          ? DateFormat.MMMMd(locale).format(date)
          : DateFormat.yMMMMd(locale).format(date),
      recurring ? l10n.datesEveryYear : l10n.datesOnce,
    ].join('  ·  ');

    final rows = <Widget>[
      if (start != null)
        AtchaListTile(
          leading: AtchaIcons.anniversary,
          title: l10n.datesStoryAnniversary,
          subtitle: l10n.datesStorySince(
            DateFormat.yMMMMd(locale).format(start),
          ),
          // The start date itself is edited in Settings.
          onPressed: () => context.push(Routes.settings),
          value: distanceText(
            l10n,
            Distance.of(
              daysBetween(
                today,
                nextOccurrenceOf(start, today, recurring: true)!,
              ),
            ),
          ),
        ),
      if (dates != null)
        for (final d in sortByNext(dates, today))
          AtchaListTile(
            leading: dateKindIcon(d.kind),
            title: d.title,
            subtitle: when(d.date, d.recurring),
            value: switch (d.nextOccurrence(today)) {
              final next? => distanceText(
                l10n,
                Distance.of(daysBetween(today, next)),
              ),
              null => l10n.datesPast,
            },
            onPressed: () => _openEditor(context, ref, d),
          ),
    ];

    return AtchaPage(
      onRefresh: () async {
        ref.invalidate(importantDatesProvider);
        await ref
            .read(importantDatesProvider.future)
            .catchError((Object _) => <ImportantDate>[]);
      },
      bottom: AtchaButton.primary(
        label: l10n.datesAdd,
        icon: AtchaIcons.addDate,
        onPressed: () => _openEditor(context, ref),
      ),
      children: [
        AtchaPageTitle(title: l10n.datesTitle, lead: l10n.datesLead),
        const SizedBox(height: AtchaSpace.x2l),
        if (dates == null && async.hasError && !async.isLoading)
          ErrorState(
            title: l10n.datesLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(importantDatesProvider),
          )
        else if (dates == null)
          Skeleton(child: SkeletonBox.lines(4, height: 18))
        else ...[
          ...rows,
          if (dates.isEmpty) ...[
            const SizedBox(height: AtchaSpace.xl),
            EmptyState(
              title: l10n.datesEmptyTitle,
              message: l10n.datesEmptyMessage,
            ),
          ],
        ],
      ],
    );
  }
}

/// Add or edit one date. Pops `true` when something changed.
class ImportantDateSheet extends ConsumerStatefulWidget {
  const ImportantDateSheet({super.key, this.existing});

  final ImportantDate? existing;

  @override
  ConsumerState<ImportantDateSheet> createState() => _ImportantDateSheetState();
}

class _ImportantDateSheetState extends ConsumerState<ImportantDateSheet> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late ImportantDateDraft _draft;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _draft =
        widget.existing?.toDraft() ??
        ImportantDateDraft(
          title: '',
          date: DateTime(now.year, now.month, now.day),
        );
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = mapError(e).message(context.l10n);
        });
      }
    }
  }

  Future<void> _save() {
    final repo = ref.read(importantDatesRepositoryProvider);
    final existing = widget.existing;
    return _run(() async {
      if (existing != null) {
        await repo.update(existing.id, _draft);
      } else {
        final couple = (await ref.read(sessionProvider.future))?.couple?.id;
        if (couple == null) throw const BackendFailure(BackendCode.notFound);
        await repo.create(_draft, coupleId: couple);
      }
    });
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.datesDeleteTitle,
      message: l10n.datesDeleteBody,
      confirmLabel: l10n.datesDeleteConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(
      () => ref
          .read(importantDatesRepositoryProvider)
          .delete(widget.existing!.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ref.read(clockProvider)();
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaTextField(
            controller: _title,
            label: l10n.datesFieldTitle,
            hint: l10n.datesTitleHint,
            maxLength: ImportantDateRules.titleMax,
            textCapitalization: TextCapitalization.sentences,
            error: _error,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(title: v)),
          ),
          const SizedBox(height: AtchaSpace.lg),
          AtchaDateField(
            label: l10n.datesFieldDate,
            value: DateFormat.yMMMMd(locale).format(_draft.date),
            onPressed: _busy
                ? null
                : () async {
                    final picked = await showAtchaDatePicker(
                      context,
                      title: l10n.datesFieldDate,
                      initial: _draft.date,
                      first: ImportantDateRules.earliest,
                      last: DateTime(today.year + 5, 12, 31),
                    );
                    if (picked != null) {
                      setState(() => _draft = _draft.copyWith(date: picked));
                    }
                  },
          ),
          const SizedBox(height: AtchaSpace.lg),
          SegmentedControl<DateKind>(
            segments: [
              for (final k in DateKind.values)
                Segment(value: k, label: dateKindLabel(l10n, k)),
            ],
            selected: _draft.kind,
            onChanged: (k) => setState(
              () => _draft = _draft.copyWith(
                kind: k,
                // Birthdays and anniversaries come back every year.
                recurring: k == DateKind.custom ? _draft.recurring : true,
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaSwitchTile(
            title: l10n.datesRecurring,
            value: _draft.recurring,
            divider: false,
            onChanged: _busy
                ? null
                : (v) => setState(() => _draft = _draft.copyWith(recurring: v)),
          ),
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.primary(
            label: l10n.commonSave,
            loading: _busy,
            onPressed: _draft.isValid && !_busy ? _save : null,
          ),
          if (widget.existing != null) ...[
            const SizedBox(height: AtchaSpace.sm),
            AtchaButton.tertiary(
              label: l10n.datesDeleteConfirm,
              icon: AtchaIcons.delete,
              expand: true,
              onPressed: _busy ? null : _delete,
            ),
          ],
        ],
      ),
    );
  }
}
