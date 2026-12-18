import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../play/domain/pack_catalog.dart';
import '../../../play/domain/topic_bond.dart';
import '../../../play/presentation/hub/atolye_looks.dart';
import '../../../play/presentation/hub/paper_bits.dart' show showPaperSheet;
import '../../../play/presentation/hub/theme_providers.dart';
import '../../../play/presentation/play_format.dart';
import 'biz_sections.dart' show BizSectionHeader;

/// The name of a bond stage, as Keşfet names it.
String _stageName(AppLocalizations l10n, BondStage stage) => switch (stage) {
  BondStage.curiosity => l10n.bondStageCuriosity,
  BondStage.closeness => l10n.bondStageCloseness,
  BondStage.trust => l10n.bondStageTrust,
  BondStage.secureBase => l10n.bondStageSecureBase,
  BondStage.deepBond => l10n.bondStageDeepBond,
};

/// One topic the couple has a badge in: the topic and how far they came.
@immutable
class BizBadge {
  const BizBadge({required this.pack, required this.bond});

  final ThemePack pack;
  final TopicBond bond;
}

/// The badges a couple has earned, from the catalog and the questions they
/// answered together in each topic: only topics they began, the deepest
/// first (then the most answered, then the catalog's order).
List<BizBadge> earnedBadges(List<ThemePack> packs, Map<String, int> together) {
  final out = [
    for (final p in packs)
      if ((together[p.id] ?? 0) > 0)
        BizBadge(
          pack: p,
          bond: TopicBond(together: together[p.id]!, total: p.questionCount),
        ),
  ];
  final order = {for (final (i, p) in packs.indexed) p.id: i};
  out.sort((a, b) {
    final stage = b.bond.stage.index.compareTo(a.bond.stage.index);
    if (stage != 0) return stage;
    final count = b.bond.together.compareTo(a.bond.together);
    if (count != 0) return count;
    return order[a.pack.id]!.compareTo(order[b.pack.id]!);
  });
  return out;
}

/// "Rozetlerimiz": a rosette for every topic the two of you began, cut from
/// the topic's medallion in its hue, with the stars of the stage you reached.
/// The shelf shows what you earned; it is not a way into a game (a tap only
/// tells the badge's topic and stage). Nothing at all until there is a first
/// badge, or while the topics cannot be read.
class BizBadges extends ConsumerWidget {
  const BizBadges({super.key, required this.side});

  /// The screen's horizontal inset on this device.
  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packs = ref.watch(packCatalogProvider).value?.packs;
    final together = ref.watch(topicBondsProvider).value;
    if (packs == null || together == null) return const SizedBox.shrink();
    final badges = earnedBadges(packs, together);
    if (badges.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final big = MediaQuery.textScalerOf(context).scale(12) / 12 >= 1.4;
    final titles = [for (final b in badges) localized(context, b.pack.title)];
    return LayoutBuilder(
      builder: (context, c) {
        final width = big
            ? 128.0
            : _tileWidth(context, c.maxWidth - side, titles);
        // Every name keeps the height of the longest, so the stars under
        // the names sit on one line.
        final lines = _nameLines(context, titles, width);
        return _shelf(context, l10n, badges, width, lines);
      },
    );
  }

  static const double _gap = 12;

  /// The badge's width on a row [visible] wide (from the gutter to the
  /// screen's edge): whole badges, then only the edge of the next one's
  /// rosette, never its name or its stars (a word cut in half reads as a
  /// mistake). The peek is as wide as the next name leaves room for.
  double _tileWidth(BuildContext context, double visible, List<String> titles) {
    const min = BizRosette.width;
    final whole = ((visible - 18 + _gap) / (min + _gap)).floor().clamp(1, 99);
    if (titles.length <= whole) return min;
    final next = titles[whole];
    final scaler = AtchaType.displayScaler(context);
    var peek = 18.0;
    var w = min;
    for (var i = 0; i < 3; i++) {
      w = math.max(min, (visible - peek) / whole - _gap);
      final p = TextPainter(
        text: TextSpan(text: next, style: _nameStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 2,
      )..layout(maxWidth: w);
      final words = p.computeLineMetrics().fold<double>(
        0,
        (most, l) => math.max(most, l.width),
      );
      p.dispose();
      // The stars are about 64 pt across.
      final room = (w - math.max(words, 64)) / 2 - 2;
      if (room >= peek) break;
      peek = math.max(8, room);
    }
    return w.floorToDouble();
  }

  Widget _shelf(
    BuildContext context,
    AppLocalizations l10n,
    List<BizBadge> badges,
    double width,
    int lines,
  ) {
    return Column(
      key: const ValueKey('biz-badges'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: BizSectionHeader(
            l10n.bizBadgesTitle,
            meta: l10n.bizBadgesCount(badges.length),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.fromLTRB(side, 4, side, 0),
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, b) in badges.indexed) ...[
                if (i > 0) const SizedBox(width: _gap),
                _BadgeTile(
                  key: ValueKey('biz-badge-${b.pack.id}'),
                  badge: b,
                  width: width,
                  lines: lines,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

final _nameStyle = AtType.lead.copyWith(fontSize: 15, height: 19 / 15);

/// The lines the longest of [titles] takes in a badge [width] wide (one or
/// two).
int _nameLines(BuildContext context, List<String> titles, double width) {
  final scaler = AtchaType.displayScaler(context);
  var most = 1;
  for (final t in titles) {
    final p = TextPainter(
      text: TextSpan(text: t, style: _nameStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: width);
    if (p.computeLineMetrics().length > most) most = 2;
    p.dispose();
  }
  return most;
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    super.key,
    required this.badge,
    required this.width,
    required this.lines,
  });

  final BizBadge badge;
  final double width;

  /// The lines every name of the shelf is given.
  final int lines;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final title = localized(context, badge.pack.title);
    final hue = topicLook(badge.pack.id).hue;
    final scaler = AtchaType.displayScaler(context);
    return AtchaPressable(
      onPressed: () => showBizBadge(context, badge),
      semanticLabel: l10n.bizBadgeSemantics(
        title,
        _stageName(l10n, badge.bond.stage),
      ),
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => SizedBox(
        width: width,
        child: Column(
          children: [
            BizRosette(packId: badge.pack.id, hue: hue),
            // The name, then its stars, in the order of Keşfet's topics. A
            // long name ("Onarım & Yeniden Bağlanma") takes a second line
            // instead of losing its end; every name keeps the shelf's height, so the
            // stars sit on one line.
            const SizedBox(height: 8),
            SizedBox(
              height: scaler.scale(19) * lines,
              child: Text(
                title,
                maxLines: lines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textScaler: scaler,
                style: _nameStyle.copyWith(color: at.ivory),
              ),
            ),
            const SizedBox(height: 5),
            _Stars(badge.bond.stage.index + 1, hue: hue, size: 11),
          ],
        ),
      ),
    );
  }
}

/// The five stars of a badge: the stages reached lit in the topic's hue, the
/// rest faint.
class _Stars extends StatelessWidget {
  const _Stars(
    this.lit, {
    required this.hue,
    required this.size,
    this.onPaper = false,
  });

  final int lit;
  final AtHue hue;
  final double size;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    // A stage still to come is an outline (the reached ones are filled), in
    // a tone that keeps above 4.5:1 on the page.
    final off = (onPaper ? at.ink : at.ivory).withValues(alpha: .62);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) SizedBox(width: size * .2),
            CustomPaint(
              size: Size.square(size),
              painter: i < lit
                  ? _StarPainter(at.hue(hue).deep)
                  : _StarPainter(off, outline: true),
            ),
          ],
        ],
      ),
    );
  }
}

/// A five-pointed star, filled or (a stage still to come) drawn as its
/// outline.
class _StarPainter extends CustomPainter {
  const _StarPainter(this.color, {this.outline = false});

  final Color color;
  final bool outline;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r * 1.06);
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r * .95 : r * .45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * radius;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    final paint = Paint()..color = color;
    if (outline) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, size.width / 11)
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color || old.outline != outline;
}

/// A rosette: the topic's medallion of the pair on a scalloped disc in the
/// topic's hue, two ribbon tails under it.
class BizRosette extends StatelessWidget {
  const BizRosette({
    super.key,
    required this.packId,
    required this.hue,
    this.scale = 1,
  });

  final String packId;
  final AtHue hue;
  final double scale;

  /// The rosette's width and height at scale 1 (the tails hang below the
  /// disc).
  static const double width = 92;
  static const double height = 108;
  static const double _disc = 84;
  static const double _medal = 64;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return ExcludeSemantics(
      child: SizedBox(
        width: width * scale,
        height: height * scale,
        child: CustomPaint(
          painter: _RosettePainter(
            petals: tone.ink,
            tails: Color.lerp(tone.deep, const Color(0xFF000000), .22)!,
            rim: at.paper,
            disc: _disc * scale,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: (_disc - _medal) / 2 * scale),
              child: TopicMedal(packId, size: _medal * scale),
            ),
          ),
        ),
      ),
    );
  }
}

class _RosettePainter extends CustomPainter {
  const _RosettePainter({
    required this.petals,
    required this.tails,
    required this.rim,
    required this.disc,
  });

  final Color petals;
  final Color tails;
  final Color rim;
  final double disc;

  @override
  void paint(Canvas canvas, Size size) {
    final r = disc / 2;
    final c = Offset(size.width / 2, r);
    final k = disc / BizRosette._disc;

    // Two ribbon tails, cut in a V at the end, hanging behind the disc.
    final tailWidth = 18 * k;
    for (final dir in const [-1, 1]) {
      final top = c + Offset(dir * 8 * k, r * .3);
      final end = Offset(c.dx + dir * 24 * k, size.height - 2 * k);
      final along = end - top;
      final n = Offset(-along.dy, along.dx) / along.distance * (tailWidth / 2);
      final notch = end - along / along.distance * (8 * k);
      final tail = Path()
        ..moveTo(top.dx + n.dx, top.dy + n.dy)
        ..lineTo(end.dx + n.dx, end.dy + n.dy)
        ..lineTo(notch.dx, notch.dy)
        ..lineTo(end.dx - n.dx, end.dy - n.dy)
        ..lineTo(top.dx - n.dx, top.dy - n.dy)
        ..close();
      // (Shadows here are blurred copies, never drawShadow: Skia's shadow
      // tessellator can spin forever on a concave path like the V cut.)
      canvas
        ..drawPath(
          tail.shift(Offset(0, 1.5 * k)),
          Paint()
            ..color = const Color(0x6614020A)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 * k),
        )
        ..drawPath(tail, Paint()..color = tails);
    }

    // The scalloped disc.
    const scallops = 18;
    final petal = Path();
    const steps = scallops * 8;
    for (var i = 0; i <= steps; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / steps;
      final radius = r * (.93 + .07 * math.cos(a * scallops).abs());
      final p = c + Offset(math.cos(a), math.sin(a)) * radius;
      if (i == 0) {
        petal.moveTo(p.dx, p.dy);
      } else {
        petal.lineTo(p.dx, p.dy);
      }
    }
    petal.close();
    canvas
      // The disc's shadow is a soft circle under it (the scallops are
      // concave: see the tails).
      ..drawCircle(
        c + Offset(0, 3 * k),
        r * .96,
        Paint()
          ..color = const Color(0x660A0005)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * k),
      )
      ..drawPath(petal, Paint()..color = petals)
      // The paper ring the medallion sits in.
      ..drawCircle(c, BizRosette._medal / 2 * k + 3 * k, Paint()..color = rim)
      ..drawCircle(
        c,
        r * .86,
        Paint()
          ..color = const Color(0x33FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, k),
      );
  }

  @override
  bool shouldRepaint(_RosettePainter old) =>
      old.petals != petals ||
      old.tails != tails ||
      old.rim != rim ||
      old.disc != disc;
}

/// A badge on its own: the rosette, the topic, the stage it marks and how
/// many questions of it you answered together. Nothing to start from here.
Future<void> showBizBadge(BuildContext context, BizBadge badge) =>
    showPaperSheet<void>(
      context,
      sheetKey: const ValueKey('biz-badge-sheet'),
      builder: (sheet) => _BadgeSheet(badge: badge),
    );

class _BadgeSheet extends StatelessWidget {
  const _BadgeSheet({required this.badge});

  final BizBadge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final hue = topicLook(badge.pack.id).hue;
    final stage = _stageName(l10n, badge.bond.stage);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BizRosette(packId: badge.pack.id, hue: hue, scale: 1.3),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(
            localized(context, badge.pack.title),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
            style: AtType.h3.copyWith(color: at.ink),
          ),
        ),
        const SizedBox(height: 10),
        _Stars(badge.bond.stage.index + 1, hue: hue, size: 16, onPaper: true),
        const SizedBox(height: 6),
        Text(
          l10n.bondStageLine(stage),
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(
            color: at.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.bizBadgeAnswered(badge.bond.together),
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: at.ink2),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.bondStarsCaption,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ink3),
        ),
        const SizedBox(height: 20),
        AtButton(
          key: const ValueKey('biz-badge-close'),
          label: l10n.commonClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
