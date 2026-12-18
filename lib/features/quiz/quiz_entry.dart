import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/time/clock.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../board/board_data.dart';
import '../session/presentation/session_controller.dart';
import '../weekly_game/deep_game_card.dart';
import 'quiz_data.dart';

/// Haftanın Quizi on Keşfet. Before this week's is played it heads the page
/// ([QuizEntry.top]); once it is played it sits with the weekly game
/// ([QuizEntry.after]) with this week's winner and "one more?".
class QuizEntry extends ConsumerWidget {
  const QuizEntry.top({super.key}) : top = true;
  const QuizEntry.after({super.key}) : top = false;

  final bool top;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(quizSummaryProvider).value;
    if (summary == null) return const SizedBox.shrink();
    final done = summary.doneThisWeek;
    // Top of the page until played; then with the weekly game.
    if (top == done) return const SizedBox.shrink();
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final champion = summary.champion?.resolve(lang);
    return Padding(
      padding: EdgeInsets.only(bottom: top ? 14 : 0, top: top ? 0 : 14),
      child: DeepGameCard(
        key: ValueKey(top ? 'quiz-entry-top' : 'quiz-entry-after'),
        title: l10n.quizTitle,
        line: done
            ? (champion == null
                  ? l10n.quizEntryAgain
                  : l10n.quizEntryDone(champion))
            : summary.inProgress
            ? l10n.quizEntryContinue
            : l10n.quizEntryLine,
        hue: AtHue.coral,
        scene: AtchaLove.cheers,
        lineKey: const ValueKey('quiz-entry-line'),
        onPressed: () async {
          await context.push(Routes.quiz);
          ref.invalidate(quizSummaryProvider);
        },
      ),
    );
  }
}

/// "Selman seni Haftanın Quizi'ne çağırıyor · Katıl": while the app is open,
/// your partner's invitation arrives as a line with one action (the push
/// covers the app being closed). Wraps the tab shell.
class QuizInviteListener extends ConsumerStatefulWidget {
  const QuizInviteListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<QuizInviteListener> createState() => _QuizInviteListenerState();
}

class _QuizInviteListenerState extends ConsumerState<QuizInviteListener> {
  String? _couple;
  StreamSubscription<void>? _sub;
  StreamSubscription<void>? _board;

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    unawaited(_board?.cancel());
    super.dispose();
  }

  void _listen(String? couple, String partner) {
    if (couple == null || couple == _couple) return;
    _couple = couple;
    unawaited(_sub?.cancel());
    // Ateş Yolu's call arrives the same way.
    unawaited(_board?.cancel());
    _board = ref.read(boardSignalProvider).invites(couple).listen((_) async {
      final allowed = await ref
          .read(boardAllowedProvider.future)
          .catchError((Object _) => false);
      if (!allowed || !mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          key: const ValueKey('board-invite-arrived'),
          duration: const Duration(seconds: 8),
          content: Text(context.l10n.boardInvitedBy(partner)),
          action: SnackBarAction(
            label: context.l10n.boardJoin,
            onPressed: () => unawaited(context.push(Routes.board)),
          ),
        ),
      );
    });
    _sub = ref.read(quizSignalProvider).invites(couple).listen((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(
          key: const ValueKey('quiz-invite-arrived'),
          duration: const Duration(seconds: 8),
          content: Text(context.l10n.quizInvitedBy(partner)),
          action: SnackBarAction(
            label: context.l10n.quizJoin,
            onPressed: () => unawaited(context.push(Routes.quiz)),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName;
    _listen(
      session?.isConnected == true ? session?.couple?.id : null,
      partner == null || partner.isEmpty
          ? context.l10n.partnerFallbackName
          : partner,
    );
    return widget.child;
  }
}

/// "Haftanın Quizi bu hafta sizi bekliyor" on Bugün: on the weekend, while
/// this week's quiz has not been played, one quiet row under the day (draws
/// nothing otherwise).
class QuizTodayLine extends ConsumerWidget {
  const QuizTodayLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    if (now.weekday < DateTime.saturday) return const SizedBox.shrink();
    final summary = ref.watch(quizSummaryProvider).value;
    if (summary == null || summary.doneThisWeek) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AtRow(
        key: const ValueKey('quiz-today-line'),
        title: l10n.todayQuizWaiting,
        meta: summary.inProgress
            ? l10n.quizEntryContinue
            : l10n.todayQuizWaitingCta,
        hue: AtHue.coral,
        icon: AtIcons.star,
        onPressed: () async {
          await context.push(Routes.quiz);
          ref.invalidate(quizSummaryProvider);
        },
      ),
    );
  }
}
