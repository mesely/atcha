import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../domain/explore_time.dart';

/// The time Keşfet was asked about this evening. It lasts as long as the app
/// is open (a quiet choice, not a setting).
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

/// The words of a time chip: "2 dk", "10 dk", "30 dk", "Bir akşam".
String exploreTimeLabel(BuildContext context, ExploreTime time) {
  final l10n = context.l10n;
  final minutes = time.minutes;
  return minutes == null ? l10n.exploreTimeEvening : l10n.guideMinutes(minutes);
}

/// "Bu akşam ne kadar vaktiniz var?" and its four chips (the board's
/// `kesfet-top`): the chosen one is filled in the section's hue. The chips
/// are 34 pt to see and 48 pt to touch.
class ExploreTimeChips extends ConsumerWidget {
  const ExploreTimeChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(exploreTimeProvider);
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.exploreTimeQuestion,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        // The chips are 48 pt high to touch and 34 to see: the board's gap
        // under the question (12) is kept to the chip's top edge.
        const SizedBox(height: 5),
        Wrap(
          spacing: 8,
          children: [
            for (final t in ExploreTime.values)
              _TimeChip(
                key: ValueKey('explore-time-${t.name}'),
                label: exploreTimeLabel(context, t),
                on: t == chosen,
                onPressed: () =>
                    ref.read(exploreTimeProvider.notifier).choose(t),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    super.key,
    required this.label,
    required this.on,
    required this.onPressed,
  });

  final String label;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(AtHue.cini);
    final bg = on ? tone.ink : at.ivory.withValues(alpha: .08);
    final fg = on ? const Color(0xFF2B0B17) : at.ivory;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: context.l10n.exploreTimeSemantics(label),
      excludeChildSemantics: true,
      selected: on,
      selectionHaptic: true,
      borderRadius: BorderRadius.circular(15),
      builder: (context, state) => Center(
        widthFactor: 1,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: ShapeDecoration(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: on
                  ? BorderSide.none
                  : BorderSide(
                      color: at.ivory.withValues(alpha: .2),
                      width: 1.2,
                    ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                style: AtType.cap.copyWith(color: fg, height: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
