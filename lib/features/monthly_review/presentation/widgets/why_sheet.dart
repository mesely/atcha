import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/review_items.dart';

/// "Neden bunu soruyoruz?": what a question is about and an honest line on
/// how much is known. With no [item], how the whole review works.
Future<void> showReviewWhy(BuildContext context, {ReviewItem? item}) =>
    showAtchaBottomSheet<void>(
      context,
      title: context.l10n.monthlyWhyTitle,
      builder: (context) {
        final type = context.type;
        final colors = context.colors;
        final l10n = context.l10n;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item != null)
              Eyebrow(item.construct.label, color: colors.textSecondary),
            if (item != null) const SizedBox(height: AtchaSpace.sm),
            Text(
              item?.construct.why ?? l10n.monthlyWhyIntro,
              style: type.body.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AtchaSpace.md),
            Text(
              l10n.monthlyWhyHonest,
              style: type.footnote.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: AtchaSpace.xl),
            AtchaButton.secondary(
              label: l10n.monthlyWhyClose,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
