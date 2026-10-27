// SUPERSEDED in 1.1 by "Bu Ay Biz" (lib/features/monthly_review): this hearts
// check-in is no longer mounted anywhere in the app. The file and the server
// tables stay (data is never dropped); delete both with the old
// `v107_lock_test` check-in group when that history is retired.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/storage/preferences.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../design/design.dart';
import '../../question/presentation/widgets/hearts_rank.dart';
import '../../session/presentation/session_controller.dart';

const checkinThemes = ['yakinlik', 'destek', 'iletisim', 'zaman', 'eglence'];

String checkinThemeLabel(BuildContext c, String key) {
  return switch (key) {
    'yakinlik' => c.l10n.checkinCloseness,
    'destek' => c.l10n.checkinSupport,
    'iletisim' => c.l10n.checkinTalking,
    'zaman' => c.l10n.checkinTimeTogether,
    _ => c.l10n.checkinFun,
  };
}

@immutable
class CheckinMonth {
  const CheckinMonth(this.month, this.me, this.partner);
  final DateTime month;
  final Map<String, int> me;
  final Map<String, int> partner;
}

@immutable
class CheckinOverview {
  const CheckinOverview({
    required this.month,
    required this.partnerDone,
    required this.history,
    this.mine,
  });

  factory CheckinOverview.fromJson(Map<String, Object?> json) {
    Map<String, int> hearts(Object? m) => {
      if (m is Map)
        for (final e in m.entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
    };
    return CheckinOverview(
      month: DateTime.parse(json['month']! as String),
      mine: json['mine'] is Map ? hearts(json['mine']) : null,
      partnerDone: json['partner_done'] == true,
      history: [
        for (final h in (json['history'] as List?) ?? const [])
          if (h is Map)
            CheckinMonth(
              DateTime.parse(h['month'] as String),
              hearts(h['me']),
              hearts(h['partner']),
            ),
      ],
    );
  }

  final DateTime month;
  final Map<String, int>? mine;
  final bool partnerDone;

  /// Months both of you filled in, newest first.
  final List<CheckinMonth> history;
}

final checkinProvider = FutureProvider<CheckinOverview?>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  final json = await ref
      .read(supabaseClientProvider)
      .rpc<Object?>('checkin_overview')
      .timeout(const Duration(seconds: 20));
  return json is Map
      ? CheckinOverview.fromJson(json.cast<String, Object?>())
      : null;
}, retry: (_, _) => null);

/// "Bu ay nasılız?": five themes, zero to five hearts each, once a month
/// and only if you feel like it. No score: once you have both answered, the
/// months line up and the card ends with one thing worth talking about.
class MonthlyCheckinCard extends ConsumerStatefulWidget {
  const MonthlyCheckinCard({super.key});

  @override
  ConsumerState<MonthlyCheckinCard> createState() => _MonthlyCheckinCardState();
}

class _MonthlyCheckinCardState extends ConsumerState<MonthlyCheckinCard> {
  Map<String, int>? _draft;
  bool _saving = false;
  String? _notice;

  String _skipKey(DateTime month) =>
      'checkin.skipped.${month.toIso8601String().substring(0, 7)}';

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null || draft.length < checkinThemes.length || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc<Object?>('checkin_save', params: {'p_hearts': draft});
      ref.invalidate(checkinProvider);
      if (mounted) setState(() => _draft = null);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(checkinProvider).value;
    if (data == null) return const SizedBox.shrink();
    final prefs = ref.read(sharedPreferencesProvider);
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    final skipped = prefs.getBool(_skipKey(data.month)) ?? false;
    final editing = _draft != null;
    // This month is open both ways once both of you have filled it in.
    final bothThisMonth =
        data.history.isNotEmpty && data.history.first.month == data.month;
    Widget note(String text) =>
        Text(text, style: type.footnote.copyWith(color: colors.textSecondary));
    void fill([Map<String, int>? from]) => setState(() => _draft = {...?from});

    final children = <Widget>[];
    if (editing) {
      for (final k in checkinThemes) {
        children
          ..add(const SizedBox(height: AtchaSpace.md))
          ..add(
            Text(
              checkinThemeLabel(context, k),
              style: type.subhead.copyWith(color: colors.textPrimary),
            ),
          )
          ..add(
            HeartsComposer(
              key: ValueKey('checkin-$k'),
              value: _draft![k],
              allowZero: true,
              onChanged: (v) => setState(() => _draft = {..._draft!, k: v}),
            ),
          );
      }
      children
        ..add(const SizedBox(height: AtchaSpace.lg))
        ..add(
          AtchaButton.primary(
            key: const ValueKey('checkin-save'),
            label: l10n.checkinSaveMyHearts,
            loading: _saving,
            onPressed: _draft!.length == checkinThemes.length ? _save : null,
          ),
        );
    } else if (data.mine == null) {
      children.addAll([
        const SizedBox(height: AtchaSpace.xs),
        note(
          skipped
              ? l10n.checkinSkipped
              : data.partnerDone
              ? l10n.checkinPartnerDoneYourTurn(partnerName)
              : l10n.checkinOptionalFiveThemesFew,
        ),
        const SizedBox(height: AtchaSpace.md),
        AtchaButton.primary(
          key: const ValueKey('checkin-fill'),
          label: skipped ? l10n.checkinFillAnyway : l10n.checkinFillIn,
          onPressed: fill,
        ),
        if (!skipped && !data.partnerDone)
          Center(
            child: AtchaButton.tertiary(
              label: l10n.checkinNotThisMonth,
              onPressed: () async {
                await prefs.setBool(_skipKey(data.month), true);
                if (mounted) setState(() {});
              },
            ),
          ),
      ]);
    } else if (!bothThisMonth) {
      children.addAll([
        const SizedBox(height: AtchaSpace.xs),
        note(
          data.partnerDone
              ? l10n.checkinBothDone
              : l10n.checkinHeartsAreSavedThey,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AtchaButton.tertiary(
            key: const ValueKey('checkin-change'),
            label: l10n.checkinChange,
            onPressed: () => fill(data.mine),
          ),
        ),
      ]);
    }
    if (!editing && data.history.isNotEmpty) {
      children.addAll(_trend(context, data.history));
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    return GlassSurface(
      key: const ValueKey('monthly-checkin'),
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(DateFormat.MMMM(locale).format(data.month)),
          const SizedBox(height: AtchaSpace.xxs),
          Semantics(
            header: true,
            child: Text(
              l10n.checkinTitle,
              style: type.title3.copyWith(color: colors.textPrimary),
            ),
          ),
          ...children,
          if (_notice case final n?) ...[
            const SizedBox(height: AtchaSpace.sm),
            Text(n, style: type.footnote.copyWith(color: colors.rose)),
          ],
        ],
      ),
    );
  }

  List<Widget> _trend(BuildContext context, List<CheckinMonth> history) {
    final colors = context.colors;
    final type = context.type;
    final latest = history.first;
    final previous = history.length > 1 ? history[1] : null;
    // The theme to talk about: the widest gap, else the lowest together.
    var topic = checkinThemes.first;
    var best = -1.0;
    for (final k in checkinThemes) {
      final gap = ((latest.me[k] ?? 0) - (latest.partner[k] ?? 0)).abs();
      final low = 10 - (latest.me[k] ?? 0) - (latest.partner[k] ?? 0);
      final score = gap * 2 + low / 10;
      if (score > best) {
        best = score;
        topic = k;
      }
    }
    return [
      const SizedBox(height: AtchaSpace.md),
      for (final k in checkinThemes)
        Padding(
          padding: const EdgeInsets.only(bottom: AtchaSpace.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  checkinThemeLabel(context, k),
                  style: type.footnote.copyWith(color: colors.textPrimary),
                ),
              ),
              // You on the left, your partner on the right, in the same
              // glass hearts as Kaç Kalp?.
              HeartsAnswer(value: latest.me[k] ?? 0, size: 14),
              const SizedBox(width: AtchaSpace.md),
              HeartsAnswer(value: latest.partner[k] ?? 0, size: 14),
              SizedBox(
                width: 24,
                child: previous == null
                    ? null
                    : Icon(
                        switch (((latest.me[k] ?? 0) + (latest.partner[k] ?? 0))
                            .compareTo(
                              (previous.me[k] ?? 0) +
                                  (previous.partner[k] ?? 0),
                            )) {
                          > 0 => AtchaIcons.chevronUp,
                          < 0 => AtchaIcons.chevronDown,
                          _ => null,
                        },
                        size: 14,
                        color: colors.textTertiary,
                      ),
              ),
            ],
          ),
        ),
      const SizedBox(height: AtchaSpace.sm),
      Text(
        context.l10n.checkinLeftRightPartnerWorth(
          checkinThemeLabel(context, topic),
        ),
        style: type.footnote.copyWith(color: colors.textSecondary),
      ),
    ];
  }
}
