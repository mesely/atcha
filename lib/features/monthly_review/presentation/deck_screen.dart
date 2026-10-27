import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../domain/review_models.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/bab_frame.dart';
import 'widgets/postcard.dart';

/// Kartpostallarımız (the board's `kartpostal_deck`): the postcards of the
/// months you looked back on, laid one over the next like a hand of cards,
/// the newest on top and the earlier ones peeking from under it. Scroll to go
/// back in time. Nothing when there are none (a month without one leaves no
/// empty slot).
class PostcardDeckScreen extends ConsumerWidget {
  const PostcardDeckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(monthlyCardsProvider);
    final cards = async.value;
    return BabFrame(
      title: l10n.monthlyBizDeck,
      trailing: AtIconButton(
        AtIcons.more,
        key: const ValueKey('deck-mementos'),
        semanticLabel: l10n.monthlyBizMementosTitle,
        onPressed: () => unawaited(context.push(Routes.mementos)),
      ),
      onRefresh: () async {
        ref.invalidate(monthlyCardsProvider);
        await ref
            .read(monthlyCardsProvider.future)
            .catchError((Object _) => const <MonthlyCard>[]);
      },
      children: [
        if (cards == null)
          if (async.hasError)
            BabNote(
              title: l10n.monthlyErrorTitle,
              message: mapError(async.error!).message(l10n),
              actionLabel: l10n.commonRetry,
              onAction: () => ref.invalidate(monthlyCardsProvider),
            )
          else
            const Skeleton(child: SkeletonBox(height: 320))
        else if (cards.isEmpty)
          BabNote(
            title: l10n.monthlyMementosEmptyTitle,
            message: l10n.monthlyDeckEmpty,
          )
        else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 290),
              child: Text(
                l10n.monthlyDeckLead,
                style: AtType.small.copyWith(color: context.at.ivory2),
              ),
            ),
          ),
          const SizedBox(height: 10),
          PostcardDeck(
            cards: cards,
            left: ref.watch(myAvatarImageProvider),
            right: ref.watch(partnerAvatarImageProvider),
            onCard: (c) =>
                unawaited(context.push(Routes.monthlyCard(c.monthKey))),
          ),
        ],
      ],
    );
  }
}

/// The fanned stack itself. Card `i` sits `step` lower than card `i − 1`, a
/// little turned the other way; older cards are painted first so the newest
/// covers them.
class PostcardDeck extends StatelessWidget {
  const PostcardDeck({
    super.key,
    required this.cards,
    required this.onCard,
    this.left,
    this.right,
  });

  /// Newest first.
  final List<MonthlyCard> cards;
  final void Function(MonthlyCard card) onCard;
  final ImageProvider? left;
  final ImageProvider? right;

  static const List<double> _tilts = [-3, 2, -1.5];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth * 300 / 342;
        final inset = box.maxWidth * 8 / 342;
        // The postcard is about 0.85 of its width tall; the next one shows
        // its lower 110.
        final cardHeight = w * 0.86;
        const step = 110.0;
        final height = 40 + step * (cards.length - 1) + cardHeight + 24;
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = cards.length - 1; i >= 0; i--)
                Positioned(
                  left: inset,
                  top: 40 + step * i,
                  child: Semantics(
                    button: true,
                    label: l10n.monthlyCardMonth(
                      TrMonth.of1(cards[i].month.month).name,
                    ),
                    excludeSemantics: true,
                    onTap: () => onCard(cards[i]),
                    child: GestureDetector(
                      key: ValueKey('deck-${cards[i].monthKey}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onCard(cards[i]),
                      child: Postcard(
                        card: cards[i],
                        width: w,
                        tilt: _tilts[i % _tilts.length],
                        brief: true,
                        leftImage: left,
                        rightImage: right,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
