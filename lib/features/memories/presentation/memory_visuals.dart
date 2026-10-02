import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/memory.dart';

/// Category labels (every category, `moment` included).
String memoryCategoryName(AppLocalizations l10n, MemoryCategory c) =>
    switch (c) {
      MemoryCategory.moment => l10n.memoryCategoryMoment,
      MemoryCategory.trip => l10n.timelineMemoryTrip,
      MemoryCategory.date => l10n.timelineMemoryDate,
      MemoryCategory.home => l10n.timelineMemoryHome,
      MemoryCategory.milestone => l10n.timelineMemoryMilestone,
      MemoryCategory.other => l10n.memoryCategoryOther,
    };

/// The glyph of a category (chips, tags).
IconData memoryCategoryIcon(MemoryCategory c) => switch (c) {
  MemoryCategory.moment => AtchaIcons.sparkle,
  MemoryCategory.trip => AtchaIcons.outdoors,
  MemoryCategory.date => AtchaIcons.wine,
  MemoryCategory.home => AtchaIcons.home,
  MemoryCategory.milestone => AtchaIcons.star,
  MemoryCategory.other => AtchaIcons.heart,
};

/// The 3D object of a category (paper cards without a photo).
AtchaObject memoryCategoryObject(MemoryCategory c) => switch (c) {
  MemoryCategory.moment => AtchaObject.sparkles,
  MemoryCategory.trip => AtchaObject.airplane,
  MemoryCategory.date => AtchaObject.wineGlass,
  MemoryCategory.home => AtchaObject.houseWithGarden,
  MemoryCategory.milestone => AtchaObject.glowingStar,
  MemoryCategory.other => AtchaObject.framedPicture,
};

/// The hero tag that flies one photo of a memory between the gallery, the
/// detail page and the viewer. The cover (index 0) is the gallery tile.
Object memoryPhotoHeroTag(String memoryId, int index) =>
    'memory-photo:$memoryId:$index';

/// The hero tag of a memory without photos (its paper card).
Object memoryPaperHeroTag(String memoryId) => 'memory-paper:$memoryId';

/// "18 Ekim 2026" (or "18 Ekim" this year, when [short]).
String memoryDay(BuildContext context, DateTime day, {bool short = false}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return short
      ? DateFormat.MMMMd(locale).format(day)
      : DateFormat.yMMMMd(locale).format(day);
}

/// "18 Ekim 2026, Cumartesi": the human date on the detail page.
String memoryLongDay(BuildContext context, DateTime day) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return '${DateFormat.yMMMMd(locale).format(day)}, '
      '${DateFormat.EEEE(locale).format(day)}';
}

/// Who added a memory, resolved against the session.
@immutable
class MemoryAuthor {
  const MemoryAuthor({
    required this.mine,
    required this.label,
    required this.initial,
    this.image,
  });

  final bool mine;

  /// "Sen ekledin" / "Emre ekledi".
  final String label;
  final String initial;
  final ImageProvider? image;

  AvatarRole get role => mine ? AvatarRole.you : AvatarRole.partner;
}

/// The author of [memory] for the signed-in couple.
MemoryAuthor memoryAuthorOf(
  BuildContext context,
  WidgetRef ref,
  Memory memory,
) {
  final l10n = context.l10n;
  final session = ref.watch(sessionProvider).value;
  final mine = memory.createdBy == null || memory.createdBy == session?.userId;
  if (mine) {
    return MemoryAuthor(
      mine: true,
      label: l10n.timelineMemoryByMe,
      initial: session?.me.firstName ?? '',
      image: ref.watch(myAvatarImageProvider),
    );
  }
  final partner = session?.partner?.firstName ?? '';
  return MemoryAuthor(
    mine: false,
    label: l10n.timelineMemoryByPartner(
      partner.isEmpty ? l10n.partnerFallbackName : partner,
    ),
    initial: partner,
    image: ref.watch(partnerAvatarImageProvider),
  );
}

/// A quiet tag: a category glyph and its name, on glass over photos or as
/// bare text on wine and paper.
class MemoryCategoryTag extends StatelessWidget {
  const MemoryCategoryTag({
    super.key,
    required this.category,
    this.glass = false,
    this.iconOnly = false,
  });

  final MemoryCategory category;
  final bool glass;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final label = memoryCategoryName(context.l10n, category);
    final color = glass ? context.colors.textPrimary : context.inkSecondary;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          memoryCategoryIcon(category),
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: color,
        ),
        if (!iconOnly) ...[
          const SizedBox(width: AtchaSpace.xs + AtchaSpace.xxs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.caption.copyWith(color: color),
            ),
          ),
        ],
      ],
    );
    if (!glass) {
      return iconOnly ? Semantics(label: label, child: content) : content;
    }
    return Semantics(
      label: iconOnly ? label : null,
      child: GlassSurface(
        borderRadius: AtchaRadius.pillAll,
        blur: 12,
        padding: EdgeInsets.symmetric(
          horizontal: iconOnly ? AtchaSpace.sm - AtchaSpace.xxs : AtchaSpace.sm,
          vertical: AtchaSpace.xs,
        ),
        child: content,
      ),
    );
  }
}
