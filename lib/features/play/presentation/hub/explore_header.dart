import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// A tab's title row (the board's `.spread` with an `.h1`): the title in the
/// serif at 38 pt and, on the right, a round button.
class ExploreTitleRow extends StatelessWidget {
  const ExploreTitleRow({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AtType.h1.copyWith(
                  fontSize: 38,
                  height: 44 / 38,
                  color: context.at.ivory,
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A section's header (the board's `.sec-h`): the title in the serif on the
/// left, a quiet "Tümü" or a line on the right. [onMeta] makes the right side
/// a 48 pt target (the row grows by 20 pt, which its margins give back).
class ExploreSectionHeader extends StatelessWidget {
  const ExploreSectionHeader(
    this.title, {
    super.key,
    this.meta,
    this.onMeta,
    this.top = 26,
    this.bottom = 8,
  });

  final String title;
  final String? meta;
  final VoidCallback? onMeta;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final metaStyle = AtType.link.copyWith(fontSize: 13, color: at.ivory2);
    final titleWidget = Semantics(
      header: true,
      child: Text(
        title,
        style: AtType.section.copyWith(color: at.ivory),
        textScaler: AtchaType.displayScaler(context),
      ),
    );
    if (meta != null && onMeta != null) {
      return Padding(
        padding: EdgeInsets.only(
          top: top > 10 ? top - 10 : 0,
          bottom: bottom > 10 ? bottom - 10 : 0,
        ),
        child: Row(
          children: [
            Expanded(child: titleWidget),
            AtchaPressable(
              onPressed: onMeta,
              semanticLabel: meta,
              excludeChildSemantics: true,
              borderRadius: BorderRadius.circular(14),
              builder: (context, state) => Align(
                alignment: Alignment.centerRight,
                widthFactor: 1,
                child: Text(meta!, style: metaStyle),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: bottom),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: titleWidget),
          if (meta != null) ...[
            const SizedBox(width: 12),
            Flexible(
              child: Text(meta!, textAlign: TextAlign.end, style: metaStyle),
            ),
          ],
        ],
      ),
    );
  }
}
