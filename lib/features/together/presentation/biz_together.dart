import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../../today/presentation/today_controller.dart';
import '../data/presence.dart';
import '../domain/together.dart';
import 'couple_faces.dart';
import 'mood.dart';
import 'mood_orb.dart';

/// Biz's "the two of you, right now": whether your partner is here and
/// today's two states (Günün hâli), read-only. A tap goes to Bugün, where
/// both can be changed and answered.
class BizTogetherNow extends ConsumerWidget {
  const BizTogetherNow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName ?? l10n.partnerFallbackName;
    final here = ref.watch(partnerPresenceProvider).value?.inApp ?? false;
    final moods =
        ref.watch(todayControllerProvider).value?.payload.moods ??
        DailyMoods.empty;
    final lines = <(Mood?, String)>[
      if (moods.mine case final m?)
        (m.mood, '${l10n.moodYours}: ${l10n.mood(m.mood)}'),
      if (moods.partner case final m?)
        (m.mood, l10n.moodPartnerState(partner, l10n.mood(m.mood))),
    ];
    return AtchaPressable(
      key: const ValueKey('biz-together-now'),
      onPressed: () => context.go(Routes.today),
      semanticLabel: [
        if (here) l10n.presenceHere(partner),
        for (final (_, t) in lines) t,
        if (lines.isEmpty) l10n.moodAsk,
      ].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: state.highlighted ? context.veil(0.08) : context.veil(0.05),
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Row(
          children: [
            CoupleFaces(partner: here ? FaceState.here : FaceState.open),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (here)
                    Text(
                      l10n.presenceHere(partner),
                      style: type.bodyStrong.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  for (final (mood, text) in lines)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          if (mood != null) ...[
                            MoodOrb(mood, size: 16),
                            const SizedBox(width: AtchaSpace.sm),
                          ],
                          Flexible(
                            child: Text(
                              text,
                              style: type.subhead.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (lines.isEmpty && !here)
                    Text(
                      l10n.moodAsk,
                      style: type.subhead.copyWith(color: colors.textSecondary),
                    ),
                ],
              ),
            ),
            Icon(AtchaIcons.forward, size: 16, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}
