import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../discuss/presentation/widgets/result_faces.dart';
import '../../domain/activity_item.dart';
import 'hearts_rank.dart';

/// The colour an option of a ranking wears in both columns, so the eye can
/// follow one option from your list to your partner's.
AtHue _optionHue(ActivityItem item, String id) {
  const cycle = [
    AtHue.coral,
    AtHue.cini,
    AtHue.lav,
    AtHue.nar,
    AtHue.sage,
    AtHue.saffron,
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
                  nameColor: context.at.ivory,
                ),
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: ResultVoiceHeader(
                  name: partnerName,
                  role: AvatarRole.partner,
                  nameColor: context.at.ivory,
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
    this.showHeader = true,
  });

  /// Without the face and name on top (inside a paper that has its own).
  final bool showHeader;
  final ActivityItem item;
  final List<String> order;

  /// The other person's order, to mark where you agree.
  final List<String> other;
  final String name;
  final AvatarRole role;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final partner = role == AvatarRole.partner;
    final head = ResultVoiceHeader(
      name: name,
      role: role,
      nameColor: context.at.ivory,
    );
    return MergeSemantics(
      child: Semantics(
        label: '$name: ${rankText(item, order, lang)}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeader) ...[head, const SizedBox(height: AtchaSpace.sm)],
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
  final AtHue hue;
  final bool partner;
  final bool agree;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: partner ? at.paper2 : at.paper,
          boxShadow: const [
            BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: tone.ink),
              const SizedBox(width: 10),
              Center(
                child: Text(
                  '$rank',
                  textScaler: AtchaType.heroNumeralScaler(context),
                  style: AtType.lead.copyWith(
                    fontSize: 24,
                    height: 1,
                    color: at.ink2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      style: AtType.small.copyWith(
                        color: at.ink,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
              ),
              if (agree)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Center(
                    child: AtIcon(
                      AtIcons.check,
                      size: 20,
                      color: const Color(0xFF3F7A4B),
                    ),
                  ),
                )
              else
                const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}
