import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme_choice.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';

/// The top of Settings: the two of you on paper, your names and your day
/// count. Opens your profile.
class CoupleHeader extends StatelessWidget {
  const CoupleHeader({
    super.key,
    required this.yourName,
    required this.partnerName,
    required this.title,
    required this.subtitle,
    required this.onPressed,
    this.yourImage,
    this.partnerImage,
  });

  final String yourName;

  /// Null while solo: the partner's place waits.
  final String? partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PaperCard(
      onPressed: onPressed,
      semanticLabel: '$title. $subtitle',
      semanticHint: l10n.settingsHeaderEdit,
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.md,
        AtchaSpace.lg,
      ),
      child: Builder(
        builder: (context) {
          final type = context.type;
          return Row(
            children: [
              PairedAvatars(
                yourName: yourName,
                partnerName: partnerName,
                yourImage: yourImage,
                partnerImage: partnerImage,
                size: 52,
              ),
              const SizedBox(width: AtchaSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: type.title3.copyWith(color: context.ink),
                    ),
                    const SizedBox(height: AtchaSpace.xxs),
                    Text(
                      subtitle,
                      style: type.subhead.copyWith(color: context.inkSecondary),
                    ),
                  ],
                ),
              ),
              Icon(
                AtchaIcons.chevron,
                size: AtchaIcons.scaled(context, 18),
                color: context.inkTertiary,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Where the flirty consent stands, drawn as the two circles: yours fills
/// when you opt in; your partner's stays a dashed outline with a lock (we
/// never show their choice) until you have both opted in, when the overlap
/// lights up.
class FlirtyConsentPanel extends StatelessWidget {
  const FlirtyConsentPanel({
    super.key,
    required this.mine,
    required this.mutual,
    required this.partnerName,
  });

  final bool mine;
  final bool mutual;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    Widget side(String who, String state, {bool lock = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          who,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
        const SizedBox(height: AtchaSpace.xxs),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lock) ...[
              Icon(
                AtchaIcons.lock,
                size: AtchaIcons.scaled(context, 13),
                color: colors.textSecondary,
              ),
              const SizedBox(width: AtchaSpace.xs),
            ],
            Flexible(
              child: Text(
                state,
                style: type.subhead.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xs, bottom: AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: 76,
                  height: 46,
                  child: CustomPaint(
                    painter: _ConsentCirclesPainter(
                      mine: mine,
                      mutual: mutual,
                      you: colors.you,
                      partner: colors.rose,
                      lens: colors.champagne,
                      outline: colors.textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AtchaSpace.lg),
              Expanded(
                child: side(
                  l10n.settingsFlirtyYou,
                  mine
                      ? l10n.settingsFlirtyStateOn
                      : l10n.settingsFlirtyStateOff,
                ),
              ),
              Expanded(
                child: side(
                  partnerName,
                  mutual
                      ? l10n.settingsFlirtyStateOn
                      : l10n.settingsFlirtyStateHidden,
                  lock: !mutual,
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.settingsFlirtyExplain,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ConsentCirclesPainter extends CustomPainter {
  const _ConsentCirclesPainter({
    required this.mine,
    required this.mutual,
    required this.you,
    required this.partner,
    required this.lens,
    required this.outline,
  });

  final bool mine;
  final bool mutual;
  final Color you;
  final Color partner;
  final Color lens;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2 - 1;
    final left = Offset(r + 1, size.height / 2);
    final right = Offset(size.width - r - 1, size.height / 2);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Partner: solid rose when mutual, otherwise a quiet dashed ring.
    if (mutual) {
      canvas.drawCircle(
        right,
        r,
        Paint()..color = partner.withValues(alpha: 0.85),
      );
    } else {
      final paint = stroke..color = outline.withValues(alpha: 0.7);
      const dashes = 18;
      for (var i = 0; i < dashes; i++) {
        final a = i * 2 * math.pi / dashes;
        canvas.drawArc(
          Rect.fromCircle(center: right, radius: r),
          a,
          math.pi / dashes,
          false,
          paint,
        );
      }
    }

    // You.
    final youRect = Rect.fromCircle(center: left, radius: r);
    if (mine) {
      canvas.drawCircle(left, r, Paint()..color = you);
    } else {
      canvas.drawCircle(
        left,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = you.withValues(alpha: 0.85),
      );
    }

    // The overlap lights up only when it's mutual.
    if (mutual) {
      final lensPath = Path.combine(
        PathOperation.intersect,
        Path()..addOval(youRect),
        Path()..addOval(Rect.fromCircle(center: right, radius: r)),
      );
      canvas.drawPath(lensPath, Paint()..color = lens);
    }
  }

  @override
  bool shouldRepaint(_ConsentCirclesPainter old) =>
      old.mine != mine || old.mutual != mutual;
}

/// The Premium entry: a champagne-tinted row with the crown.
class PremiumEntry extends StatelessWidget {
  const PremiumEntry({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onPressed,
    this.value,
  });

  final String title;
  final String subtitle;
  final String? value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?value, subtitle].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(color: colors.champagne.withValues(alpha: 0.35)),
          gradient: LinearGradient(
            colors: [
              colors.champagne.withValues(
                alpha: state.highlighted ? 0.18 : 0.12,
              ),
              colors.champagne.withValues(alpha: 0.03),
            ],
          ),
        ),
        child: Row(
          children: [
            // Premium's own membership art, the same one Biz links with.
            const SizedBox(
              width: 56,
              height: 56,
              child: AtchaArt(AtchaArtwork.premiumSupport, maxHeight: 56),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: type.body.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    subtitle,
                    style: type.subhead.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AtchaSpace.sm),
              Text(
                value!,
                style: type.subhead.copyWith(
                  color: colors.champagne,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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

/// After an unlink (by either of you): what happened and the way back.
class PartnerLeftCard extends StatelessWidget {
  const PartnerLeftCard({
    super.key,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return GlassSurface(
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ObjectGlyph(AtchaObject.link),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.headline.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: AtchaSpace.xs),
                    Text(
                      body,
                      style: type.subhead.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.lg),
          AtchaButton.secondary(
            label: actionLabel,
            icon: AtchaIcons.link,
            compact: true,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

/// "Görünüm": the two themes side by side, each previewed in its own
/// colors (its world, a slip of paper, its main action), the chosen one
/// checked. A device choice; the partner keeps theirs.
class ThemeChoice extends ConsumerWidget {
  const ThemeChoice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final chosen = ref.watch(themeChoiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AtchaSpace.xs,
            bottom: AtchaSpace.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l10n.settingsSectionAppearance,
              style: type.footnote.copyWith(
                color: colors.textTertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, v) in AtchaThemeVariant.values.indexed) ...[
              if (i > 0) const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: _ThemeSwatch(
                  variant: v,
                  title: switch (v) {
                    AtchaThemeVariant.red => l10n.settingsThemeRed,
                    AtchaThemeVariant.yellow => l10n.settingsThemeYellow,
                  },
                  detail: switch (v) {
                    AtchaThemeVariant.red => l10n.settingsThemeRedDetail,
                    AtchaThemeVariant.yellow => l10n.settingsThemeYellowDetail,
                  },
                  selected: v == chosen,
                  onPressed: () =>
                      ref.read(themeChoiceProvider.notifier).choose(v),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        Padding(
          padding: const EdgeInsets.only(left: AtchaSpace.xs),
          child: Text(
            l10n.settingsThemeNote,
            style: type.caption.copyWith(color: colors.textTertiary),
          ),
        ),
      ],
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.variant,
    required this.title,
    required this.detail,
    required this.selected,
    required this.onPressed,
  });

  final AtchaThemeVariant variant;
  final String title;
  final String detail;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final here = context.colors;
    final type = context.type;
    // The preview is painted in the swatch's own theme.
    final c = AtchaColors.forVariant(variant);
    final t = c.tones;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: '$title. $detail',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        curve: context.motion.curve,
        padding: const EdgeInsets.all(AtchaSpace.xs),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(
            color: selected ? here.rose : here.borderSubtle,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? here.glowShadow(here.rose, strength: 0.6)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.25,
              child: Container(
                padding: const EdgeInsets.all(AtchaSpace.md),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AtchaRadius.lg - 4),
                  gradient: RadialGradient(
                    center: const Alignment(0.8, -0.9),
                    radius: 1.3,
                    colors: [
                      Color.lerp(t.glowMain, t.worldTop, 0.35)!,
                      t.worldMid,
                      t.worldBottom,
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _dot(t.youFill, null),
                        Transform.translate(
                          offset: const Offset(-5, 0),
                          child: _dot(null, t.accent),
                        ),
                        const Spacer(),
                        if (selected)
                          Icon(
                            AtchaIcons.checkFill,
                            size: AtchaIcons.sizeSmall,
                            color: t.accent,
                          ),
                      ],
                    ),
                    const Spacer(),
                    // A slip of paper and the main action.
                    Container(
                      height: AtchaSpace.lg,
                      decoration: BoxDecoration(
                        borderRadius: AtchaRadius.xsAll,
                        gradient: c.paperGradient,
                        boxShadow: [
                          BoxShadow(
                            color: c.shade(0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.xs + 2),
                    FractionallySizedBox(
                      widthFactor: 0.62,
                      child: Container(
                        height: AtchaSpace.md,
                        decoration: BoxDecoration(
                          borderRadius: AtchaRadius.pillAll,
                          gradient: c.actionGradient,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.sm,
                AtchaSpace.sm,
                AtchaSpace.sm,
                AtchaSpace.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.headline.copyWith(color: here.textPrimary),
                  ),
                  Text(
                    detail,
                    style: type.caption.copyWith(color: here.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color? fill, Color? ring) => Container(
    width: 16,
    height: 16,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fill,
      border: ring == null ? null : Border.all(color: ring, width: 1.5),
    ),
  );
}
