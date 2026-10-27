import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../discuss/presentation/widgets/result_faces.dart';
import '../../domain/activity_item.dart';
import 'hearts_rank.dart';

/// The colour an option of a ranking wears in both columns, so the eye can
/// follow one option from your list to your partner's.
AtchaHue _optionHue(ActivityItem item, String id) {
  const cycle = [
    AtchaHue.play,
    AtchaHue.journey,
    AtchaHue.deep,
    AtchaHue.shared,
    AtchaHue.talk,
    AtchaHue.daily,
  ];
  final i = item.options.indexWhere((o) => o.id == id);
  return cycle[(i < 0 ? 0 : i) % cycle.length];
}

/// A "Sırala" result: your order on the left, your partner's on the right,
/// rank by rank, one option per row. An option wears the same colour in both
/// columns; a row where you put the same option in the same place carries a
/// check.
class RankCompare extends StatelessWidget {
  const RankCompare({
    super.key,
    required this.item,
    required this.mine,
    required this.theirs,
    required this.myName,
    required this.partnerName,
  });

  final ActivityItem item;
  final List<String> mine;
  final List<String> theirs;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    // At large text the two lists stack, each with its own header.
    if (MediaQuery.textScalerOf(context).scale(13) > 19.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RankColumn(
            item: item,
            order: mine,
            other: theirs,
            name: myName,
            role: AvatarRole.you,
          ),
          const SizedBox(height: AtchaSpace.lg),
          RankColumn(
            item: item,
            order: theirs,
            other: mine,
            name: partnerName,
            role: AvatarRole.partner,
          ),
        ],
      );
    }
    // Side by side, rank by rank: the two options of one rank share a row
    // and its height, so neither list ever runs ahead of the other.
    final ranks = math.max(mine.length, theirs.length);
    return Semantics(
      container: true,
      label:
          '$myName: ${rankText(item, mine, lang)}. '
          '$partnerName: ${rankText(item, theirs, lang)}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ResultVoiceHeader(
                  name: myName,
                  role: AvatarRole.you,
                  nameColor: context.colors.textPrimary,
                ),
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: ResultVoiceHeader(
                  name: partnerName,
                  role: AvatarRole.partner,
                  nameColor: context.colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          for (var i = 0; i < ranks; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AtchaSpace.xs),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _pairRow(context, i, mine, theirs, false)),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(child: _pairRow(context, i, theirs, mine, true)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pairRow(
    BuildContext context,
    int i,
    List<String> order,
    List<String> other,
    bool partner,
  ) {
    if (i >= order.length) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final id = order[i];
    return _RankRow(
      rank: i + 1,
      label: item.option(id)?.label.resolve(lang) ?? '',
      hue: _optionHue(item, id),
      partner: partner,
      agree: i < other.length && other[i] == id,
    );
  }
}

/// One person's ranking: their face and name on top, then the options in
/// their order. Yours reads from the left, your partner's mirrors to the
/// right.
class RankColumn extends StatelessWidget {
  const RankColumn({
    super.key,
    required this.item,
    required this.order,
    required this.other,
    required this.name,
    required this.role,
  });

  final ActivityItem item;
  final List<String> order;

  /// The other person's order, to mark where you agree.
  final List<String> other;
  final String name;
  final AvatarRole role;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final partner = role == AvatarRole.partner;
    final head = ResultVoiceHeader(
      name: name,
      role: role,
      nameColor: colors.textPrimary,
    );
    return MergeSemantics(
      child: Semantics(
        label: '$name: ${rankText(item, order, lang)}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            const SizedBox(height: AtchaSpace.sm),
            for (final (i, id) in order.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AtchaSpace.xs),
                child: _RankRow(
                  rank: i + 1,
                  label: item.option(id)?.label.resolve(lang) ?? '',
                  hue: _optionHue(item, id),
                  partner: partner,
                  agree: i < other.length && other[i] == id,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.label,
    required this.hue,
    required this.partner,
    required this.agree,
  });

  final int rank;
  final String label;
  final AtchaHue hue;
  final bool partner;
  final bool agree;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final tone = colors.hue(hue);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: partner ? colors.blush : colors.paperHighlight,
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: tone.deepInk.withValues(alpha: 0.85)),
              const SizedBox(width: AtchaSpace.sm),
              Center(
                child: Text(
                  '$rank',
                  style: type
                      .tabular(type.heroNumeral)
                      .copyWith(
                        fontSize: 24,
                        height: 1,
                        letterSpacing: 0,
                        color: colors.onPaperSecondary,
                      ),
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      style: type.footnote.copyWith(
                        color: colors.onPaper,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
              ),
              if (agree)
                Padding(
                  padding: const EdgeInsets.only(right: AtchaSpace.sm),
                  child: Center(
                    child: Icon(
                      AtchaIcons.checkFill,
                      size: AtchaIcons.sizeSmall,
                      color: Color.lerp(colors.sage, colors.onPaper, 0.35),
                    ),
                  ),
                )
              else
                const SizedBox(width: AtchaSpace.sm),
            ],
          ),
        ),
      ),
    );
  }
}
