import '../../../../design/art/art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/memory.dart';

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

/// The 3D object that stands for a category (a note tile's keepsake, the
/// editor's kind picker). The same category always gets the same object.
AtchaObject memoryCategoryObject(MemoryCategory c) => switch (c) {
  MemoryCategory.moment => AtchaObject.sparkles,
  MemoryCategory.trip => AtchaObject.worldMap,
  MemoryCategory.date => AtchaObject.wineGlass,
  MemoryCategory.home => AtchaObject.houseWithGarden,
  MemoryCategory.milestone => AtchaObject.glowingStar,
  MemoryCategory.other => AtchaObject.loveLetter,
};
