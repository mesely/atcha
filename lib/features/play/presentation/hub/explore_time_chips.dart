import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../domain/explore_time.dart';

/// The time Keşfet was asked about today. It lasts as long as the app is
/// open (a quiet choice, not a setting).
final exploreTimeProvider = NotifierProvider<ExploreTimeChoice, ExploreTime>(
  ExploreTimeChoice.new,
);

class ExploreTimeChoice extends Notifier<ExploreTime> {
  @override
  ExploreTime build() => ExploreTime.defaultChoice;

  // The setter-shaped `set` is the notifier's whole API.
  // ignore: use_setters_to_change_properties
  void choose(ExploreTime time) => state = time;
}

/// The words of a choice: "Bugün yoğunum", "Dengeli bir gün", "Bugün tamamen
/// partnerimin olabilirim".
String exploreTimeLabel(BuildContext context, ExploreTime time) {
  final l10n = context.l10n;
  return switch (time) {
    ExploreTime.busy => l10n.exploreTimeBusyTitle,
    ExploreTime.balanced => l10n.exploreTimeBalancedTitle,
    ExploreTime.free => l10n.exploreTimeFreeTitle,
  };
}

String _body(BuildContext context, ExploreTime time) {
  final l10n = context.l10n;
  return switch (time) {
    ExploreTime.busy => l10n.exploreTimeBusyBody,
    ExploreTime.balanced => l10n.exploreTimeBalancedBody,
    ExploreTime.free => l10n.exploreTimeFreeBody,
  };
}

(String, AtHue) _look(ExploreTime time) => switch (time) {
  ExploreTime.busy => (AtIcons.hourglass, AtHue.saffron),
  ExploreTime.balanced => (AtIcons.clock, AtHue.cini),
  ExploreTime.free => (AtIcons.heart, AtHue.rose),
};

/// "Bugün birbiriniz için ne kadar vaktiniz var?" and its three answers, one
/// row each across the page's width: the chosen one is lit in its own hue with
/// a filled mark. Each row is a full-width target, not a chip to aim at.
class ExploreTimeChips extends ConsumerWidget {
  const ExploreTimeChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(exploreTimeProvider);
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.exploreTimeQuestion,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 10),
        for (final (i, t) in ExploreTime.values.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          _TimeRow(
            key: ValueKey('explore-time-${t.name}'),
            time: t,
            on: t == chosen,
            onPressed: () => ref.read(exploreTimeProvider.notifier).choose(t),
          ),
        ],
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    super.key,
    required this.time,
    required this.on,
    required this.onPressed,
  });

  final ExploreTime time;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (icon, hue) = _look(time);
    final tone = at.hue(hue);
    final label = exploreTimeLabel(context, time);
    final body = _body(context, time);
    final radius = BorderRadius.circular(18);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '${context.l10n.exploreTimeSemantics(label)}. $body',
      excludeChildSemantics: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      borderRadius: radius,
      scaleOnPress: false,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
        decoration: ShapeDecoration(
          color: on
              ? tone.ink.withValues(alpha: .16)
              : at.ivory.withValues(alpha: .06),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: on ? tone.ink : at.ivory.withValues(alpha: .14),
              width: on ? 1.6 : 1.2,
            ),
          ),
        ),
        child: Row(
          children: [
            AtTile(hue: hue, icon: icon, size: 40, radius: 13),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AtType.rowTitle.copyWith(
                      color: at.ivory,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: AtType.cap.copyWith(color: at.ivory3)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _Mark(on: on, color: tone.ink),
          ],
        ),
      ),
    );
  }
}

/// A round mark: empty ring when off, a filled disc with a tick when on.
class _Mark extends StatelessWidget {
  const _Mark({required this.on, required this.color});

  final bool on;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AnimatedContainer(
      duration: context.motion.fast,
      curve: context.motion.curve,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? color : Colors.transparent,
        border: on
            ? null
            : Border.all(color: at.ivory.withValues(alpha: .3), width: 1.6),
      ),
      child: on
          ? const Center(
              child: AtIcon(AtIcons.check, size: 15, color: Color(0xFF2B0B17)),
            )
          : null,
    );
  }
}
