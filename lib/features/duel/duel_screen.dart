import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../design/design.dart';
import '../session/presentation/session_controller.dart';
import 'duel_data.dart';

String _t(BuildContext c, String tr, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : tr;

/// Haftanın Düellosu: 64 options, the leader stays and meets the next
/// challenger until one is left. Your bracket saves as you go; the two
/// champions open side by side once you have both finished.
class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen({super.key});

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen> {
  DuelProgress? _progress;
  String? _topic;
  int _unsaved = 0;
  bool _saving = false;
  String? _notice;

  Future<void> _save({bool force = false}) async {
    final p = _progress;
    final topic = _topic;
    if (p == null || topic == null || _saving) return;
    if (!force && _unsaved < 5 && !p.finished) return;
    _saving = true;
    try {
      await ref.read(duelRepositoryProvider).save(topic, p);
      _unsaved = 0;
      if (p.finished) ref.invalidate(duelProvider);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _notice = mapError(e).message(context.l10n));
      }
    } finally {
      _saving = false;
    }
  }

  @override
  void deactivate() {
    unawaited(_save(force: true));
    super.deactivate();
  }

  void _pick(bool leaderWins) {
    final p = _progress;
    if (p == null || p.finished) return;
    setState(() {
      _progress = p.pick(leaderWins: leaderWins);
      _unsaved++;
      _notice = null;
    });
    unawaited(_save());
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(duelProvider);
    final week = async.value;
    final session = ref.watch(sessionProvider).value;
    final partnerName = session?.partner?.firstName.isNotEmpty == true
        ? session!.partner!.firstName
        : context.l10n.partnerFallbackName;
    if (week == null) {
      return AtchaPage(
        children: [
          AtchaPageTitle(
            title: _t(context, 'Haftanın Düellosu', 'Duel of the week'),
          ),
          const SizedBox(height: AtchaSpace.x2l),
          if (async.hasError)
            ErrorState(
              message: mapError(async.error!).message(context.l10n),
              onRetry: () => ref.invalidate(duelProvider),
            )
          else
            const SkeletonBox(height: 280, radius: AtchaRadius.lgAll),
        ],
      );
    }
    if (_topic != week.topicId) {
      _topic = week.topicId;
      _progress =
          week.mine ?? DuelProgress.start(week.options.length, week.seed);
    }
    final p = _progress!;
    final lang = Localizations.localeOf(context).languageCode;
    final title = week.title.resolve(lang);
    return AtchaPage(
      notice: _notice,
      children: [
        Eyebrow(_t(context, 'HAFTANIN DÜELLOSU', 'DUEL OF THE WEEK')),
        const SizedBox(height: AtchaSpace.xs),
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.type.title1.copyWith(
              color: context.colors.textPrimary,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (!p.finished)
          _Bracket(progress: p, options: week.options, onPick: _pick)
        else
          _Results(week: week, mine: p, partnerName: partnerName),
      ],
    );
  }
}

class _Bracket extends StatelessWidget {
  const _Bracket({
    required this.progress,
    required this.options,
    required this.onPick,
  });

  final DuelProgress progress;
  final List<String> options;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final p = progress;
    final leader = options[p.champion];
    final challenger = options[p.challenger!];
    final streak = p.wins[p.champion] ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _t(context, 'Lider devam eder', 'The leader stays'),
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
            ),
            Text(
              '${p.picks + 1} / ${p.total}',
              style: type
                  .tabular(type.footnote)
                  .copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xs),
        ClipRRect(
          borderRadius: AtchaRadius.pillAll,
          child: LinearProgressIndicator(
            value: p.picks / p.total,
            minHeight: 4,
            color: colors.rose,
            backgroundColor: colors.rose.withValues(alpha: 0.15),
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _Side(
          key: ValueKey('duel-leader-$leader'),
          label: leader,
          badge: streak > 0
              ? _t(
                  context,
                  'Lider · $streak galibiyet',
                  'Leader · $streak wins',
                )
              : _t(context, 'Lider', 'Leader'),
          leading: true,
          onPressed: () => onPick(true),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
          child: Center(
            child: Text(
              _t(context, 'ya da', 'or'),
              style: type.footnote.copyWith(
                color: colors.textTertiary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
        _Side(
          key: ValueKey('duel-challenger-$challenger'),
          label: challenger,
          badge: _t(context, 'Rakip', 'Challenger'),
          leading: false,
          onPressed: () => onPick(false),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          _t(
            context,
            'İstediğin an çıkabilirsin; kaldığın yerden devam edersin.',
            'Leave any time; you pick up where you left off.',
          ),
          textAlign: TextAlign.center,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    super.key,
    required this.label,
    required this.badge,
    required this.leading,
    required this.onPressed,
  });

  final String label;
  final String badge;
  final bool leading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      semanticLabel: '$badge: $label',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      haptic: AtchaHaptic.selection,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: onPressed,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.all(AtchaSpace.lg),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: leading
              ? colors.rose.withValues(alpha: state.highlighted ? 0.26 : 0.16)
              : colors.glassBorder.withValues(
                  alpha: state.highlighted ? 0.3 : 0.14,
                ),
          border: Border.all(
            color: leading
                ? colors.rose.withValues(alpha: 0.7)
                : colors.glassBorder,
            width: leading ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              badge,
              style: type.caption.copyWith(
                color: leading ? colors.rose : colors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              label,
              textAlign: TextAlign.center,
              style: type.title2.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.week,
    required this.mine,
    required this.partnerName,
  });

  final DuelWeek week;
  final DuelProgress mine;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final partner = week.partner;
    final same = partner != null && partner.champion == mine.champion;
    Widget column(String who, DuelProgress p) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(who, style: type.caption.copyWith(color: colors.textTertiary)),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            week.options[p.champion],
            style: type.title3.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.sm),
          for (final (i, o) in p.top(5).skip(1).indexed)
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xxs),
              child: Text(
                '${i + 2}. ${week.options[o]}',
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSurface(
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                partner == null
                    ? _t(context, 'Senin şampiyonun', 'Your champion')
                    : same
                    ? _t(
                        context,
                        'Aynı şampiyon! Bu hafta aynı yerdesiniz.',
                        'Same champion! You are on the same page.',
                      )
                    : _t(
                        context,
                        'Şampiyonlarınız farklı: bunu konuşmak eğlenceli olabilir.',
                        'Different champions: a fun one to talk about.',
                      ),
                style: type.headline.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  column(context.l10n.you, mine),
                  if (partner != null) ...[
                    const SizedBox(width: AtchaSpace.lg),
                    column(partnerName, partner),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (partner == null) ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            week.partnerStarted
                ? _t(
                    context,
                    '$partnerName düellonun ortasında. O da bitirince sonuçlarınız yan yana açılacak.',
                    '$partnerName is midway. Your results open side by side when they finish.',
                  )
                : _t(
                    context,
                    '$partnerName henüz başlamadı. O da bitirince sonuçlarınız yan yana açılacak.',
                    '$partnerName has not started yet. Your results open side by side when they finish.',
                  ),
            textAlign: TextAlign.center,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: AtchaSpace.lg),
        Text(
          _t(
            context,
            'Yeni düello pazartesi geliyor.',
            'A new duel arrives on Monday.',
          ),
          textAlign: TextAlign.center,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

/// The framed row at the top of Keşfet: this week's duel, the size of a
/// settings row, clearly different from the shelves under it.
class DuelEntry extends ConsumerWidget {
  const DuelEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(duelProvider).value;
    if (week == null) return const SizedBox.shrink();
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final mine = week.mine;
    final status = mine == null
        ? _t(
            context,
            '64 seçenek · lider devam eder',
            '64 options · the leader stays',
          )
        : mine.finished && week.partner != null
        ? _t(context, 'Sonuçlar yan yana hazır', 'Results are ready')
        : mine.finished
        ? _t(
            context,
            'Sen bitirdin · partnerin bekleniyor',
            'You finished · waiting for your partner',
          )
        : _t(
            context,
            'Devam et · ${mine.picks}/${mine.total}',
            'Continue · ${mine.picks}/${mine.total}',
          );
    return AtchaPressable(
      key: const ValueKey('duel-entry'),
      semanticLabel:
          '${_t(context, 'Haftanın Düellosu', 'Duel of the week')}: ${week.title.resolve(lang)}. $status',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: () => unawaited(context.push(Routes.duel)),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: colors.rose.withValues(alpha: state.highlighted ? 0.14 : 0.07),
          border: Border.all(
            color: colors.rose.withValues(alpha: 0.65),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.rose.withValues(alpha: 0.18),
              ),
              child: Icon(AtchaIcons.sparkleFill, size: 18, color: colors.rose),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_t(context, 'Haftanın Düellosu', 'Duel of the week')} · ${week.title.resolve(lang)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.subhead.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.scaled(context, 16),
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
