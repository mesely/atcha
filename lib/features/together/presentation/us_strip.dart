import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../data/presence.dart';
import 'couple_faces.dart';

/// Today's "us" strip: the two of you, and whether your partner is here right
/// now; when they are not, what the day looks like for the two of you.
///
/// (Günün hâli was retired from the interface in 1.0.9; its history stays in
/// the database.)
class UsStrip extends ConsumerWidget {
  const UsStrip({super.key, this.statusLine});

  /// What the day looks like for the two of you (from Today), shown when
  /// your partner is not here right now.
  final String? statusLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final session = ref.watch(sessionProvider).value;
    final presence = ref.watch(partnerPresenceProvider).value;
    final partnerName = session?.partner?.firstName;
    final connected = session?.isConnected ?? false;
    final here = connected && (presence?.inApp ?? false);
    final line = !connected
        ? null
        : here
        ? l10n.presenceHere(partnerName ?? l10n.partnerFallbackName)
        : statusLine;
    if (line == null) return const SizedBox.shrink();
    // The faces already sit at the top of the screen: they come back here
    // only to say that your partner is here right now.
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.lg),
      child: Row(
        children: [
          if (here) ...[
            const CoupleFaces(partner: FaceState.here),
            const SizedBox(width: AtchaSpace.md),
          ],
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                line,
                style: (here ? type.bodyStrong : type.subhead).copyWith(
                  color: here ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
