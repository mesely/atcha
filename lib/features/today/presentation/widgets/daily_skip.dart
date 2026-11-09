import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../question/data/question_trust_repository.dart';

/// "Başka bir soru" under today's question, while nobody has answered it
/// (report 6, Agapé's skip). A sheet offers another question or "Bize
/// uygun değil"; the server swaps the item for both partners, once a day.
class DailySkipLink extends ConsumerStatefulWidget {
  const DailySkipLink({
    super.key,
    required this.itemId,
    required this.onSkipped,
  });

  final String itemId;

  /// Called after the server swapped the question (refresh Today).
  final Future<void> Function() onSkipped;

  @override
  ConsumerState<DailySkipLink> createState() => _DailySkipLinkState();
}

class _DailySkipLinkState extends ConsumerState<DailySkipLink> {
  bool _busy = false;
  String? _notice;

  Future<void> _skip() async {
    final l10n = context.l10n;
    final reason = await showAtchaBottomSheet<SkipReason>(
      context,
      title: l10n.dailySkipTitle,
      builder: (context) => const DailySkipSheet(),
    );
    if (reason == null || !mounted) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await ref
          .read(questionTrustRepositoryProvider)
          .skipDaily(widget.itemId, reason);
      await widget.onSkipped();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // On the paper of the question: its link is the second ink.
        AtLink(
          context.l10n.dailySkip,
          onPaper: true,
          onPressed: _busy ? null : () => unawaited(_skip()),
        ),
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _notice!,
                textAlign: TextAlign.center,
                style: AtType.cap.copyWith(color: at.ink2),
              ),
            ),
          ),
      ],
    );
  }
}

/// The two ways to skip, each with what happens next.
class DailySkipSheet extends StatelessWidget {
  const DailySkipSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.dailySkipBody,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 20),
        AtButton(
          label: l10n.dailySkipAnother,
          kind: AtButtonKind.canvas,
          icon: AtIcons.shuffle,
          onPressed: () => Navigator.of(context).pop(SkipReason.skip),
        ),
        const SizedBox(height: 10),
        AtButton(
          label: l10n.dailySkipNotForUs,
          kind: AtButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(SkipReason.notForUs),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.dailySkipNotForUsDetail,
          textAlign: TextAlign.center,
          style: AtType.cap.copyWith(color: at.ivory3),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
