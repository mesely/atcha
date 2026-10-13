import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/milestones.dart';
import '../us_format.dart';

/// The tab header every tab shares: the title on the leading edge, the
/// paired avatars (profile and settings) on the trailing edge. Biz adds
/// the one action it owns: a new memory.
class BizTabHeader extends StatelessWidget {
  const BizTabHeader({
    super.key,
    required this.yourName,
    required this.onAvatarsPressed,
    this.partnerName,
    this.yourImage,
    this.partnerImage,
    this.onAddMemory,
    this.nickname,
  });

  final String yourName;
  final String? partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final VoidCallback onAvatarsPressed;
  final VoidCallback? onAddMemory;

  /// The couple's own name for themselves ("Bizim için").
  final String? nickname;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The pinned bar already says "Biz": this line is yours.
    final name = nickname?.trim().isNotEmpty == true
        ? nickname!.trim()
        : partnerName?.isNotEmpty == true && yourName.isNotEmpty
        ? '$yourName & $partnerName'
        : l10n.navUs;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.title1.copyWith(
                color: context.colors.textPrimary,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
        ),
        if (onAddMemory != null) ...[
          AtchaIconButton(
            icon: AtchaIcons.add,
            style: AtchaIconButtonStyle.glass,
            semanticLabel: l10n.usAddMemory,
            onPressed: onAddMemory,
          ),
        ],
      ],
    );
  }
}

/// Size of the hero's faces.
const double _heroAvatarSize = 64;

/// Size of the faces in the connected (compact) row, set against the
/// compact serif count.
const double _compactAvatarSize = 48;

/// The serif count in the connected row: a step under the hero's 64 so the
/// week and the calendar keep the first screen.
const double _compactNumeralSize = 52;

/// How far the hero's glow reaches past its box.
const double _glowBleed = 120;

/// The top of Biz: the two of you, and how long your story is. The day
/// count is the screen's one serif numeral; everything around it is quiet.
class BizHero extends StatelessWidget {
  const BizHero({
    super.key,
    required this.yourName,
    required this.clock,
    required this.onAvatarsPressed,
    this.partnerName,
    this.yourImage,
    this.partnerImage,
    this.compact = false,
    this.namedAbove = true,
  });

  final bool compact;

  /// The page title above already shows your two names (no couple name
  /// replaces them), so the compact row does not repeat them.
  final bool namedAbove;
  final String yourName;
  final String? partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final CoupleClock clock;
  final VoidCallback onAvatarsPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final partner = partnerName;
    final names = partner == null
        ? yourName
        : l10n.usCoupleNames(yourName, partner);
    final dayNumber = clock.dayNumber;
    final origin = clock.origin;
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (compact) {
      // The page title above already says who you are, so this row is the
      // faces and the count: faces on the leading edge, the serif numeral
      // on the trailing edge, both on one centre line. The names come back
      // beside the faces only when a couple name has taken the title.
      return Padding(
        padding: const EdgeInsets.only(top: AtchaSpace.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PairedAvatars(
              yourName: yourName,
              partnerName: partner,
              yourImage: yourImage,
              partnerImage: partnerImage,
              size: _compactAvatarSize,
              onPressed: onAvatarsPressed,
            ),
            if (!namedAbove) ...[
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Text(
                  names,
                  style: type.subhead.copyWith(color: colors.textSecondary),
                ),
              ),
            ],
            if (dayNumber != null) ...[
              const SizedBox(width: AtchaSpace.md),
              // Loose, so the count keeps its natural width on the
              // trailing edge and still yields room before it could
              // overflow at large text.
              Flexible(
                key: const ValueKey('biz-day-count'),
                child: Semantics(
                  label: l10n.usDaysTogetherSemantics(dayNumber),
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$dayNumber',
                          style: type.heroNumeral.copyWith(
                            color: colors.textPrimary,
                            fontSize: _compactNumeralSize,
                          ),
                          textScaler: AtchaType.heroNumeralScaler(context),
                        ),
                      ),
                      Text(
                        l10n.usDaysTogetherLabel(dayNumber),
                        textAlign: TextAlign.center,
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        // A soft rose glow behind the numeral: depth, not decoration. It
        // reaches past the hero so it fades out before any edge.
        Positioned(
          left: -_glowBleed,
          right: -_glowBleed,
          top: -_glowBleed / 2,
          bottom: -_glowBleed / 2,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.15),
                  colors: [
                    colors.glowRose.withValues(alpha: 0.14),
                    colors.glowRose.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.lg),
          child: Column(
            children: [
              PairedAvatars(
                yourName: yourName,
                partnerName: partner,
                yourImage: yourImage,
                partnerImage: partnerImage,
                size: _heroAvatarSize,
                onPressed: onAvatarsPressed,
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                names,
                textAlign: TextAlign.center,
                style: type.title3.copyWith(color: colors.textPrimary),
              ),
              if (dayNumber != null) ...[
                const SizedBox(height: AtchaSpace.xs),
                Semantics(
                  label: l10n.usDaysTogetherSemantics(dayNumber),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$dayNumber',
                          style: type.heroNumeral.copyWith(
                            color: colors.textPrimary,
                          ),
                          textScaler: AtchaType.heroNumeralScaler(context),
                        ),
                      ),
                      Eyebrow(
                        l10n.usDaysTogetherLabel(dayNumber),
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
                if (origin != null && dayNumber > 1) ...[
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    l10n.usSinceDate(longDate(locale, origin)),
                    textAlign: TextAlign.center,
                    style: type.footnote.copyWith(color: colors.textTertiary),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
