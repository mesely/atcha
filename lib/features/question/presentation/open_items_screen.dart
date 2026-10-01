import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../data/answer_outbox.dart';
import '../data/answer_repository.dart';
import '../domain/activity_item.dart';

/// Unrevealed daily questions from the last 30 days.
final openItemsProvider = FutureProvider.autoDispose<List<ActivityItem>>(
  (ref) => ref.watch(answerRepositoryProvider).openItems(),
  retry: (_, _) => null,
);

/// "Açık sorular": earlier questions that are still open. Never framed as
/// missed — they simply stay answerable.
class OpenItemsScreen extends ConsumerWidget {
  const OpenItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final items = ref.watch(openItemsProvider);

    Future<void> open(ActivityItem item) async {
      await context.push(Routes.answer(item.id));
      ref.invalidate(openItemsProvider);
    }

    final Widget content = switch (items) {
      AsyncData(:final value) when value.isEmpty => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.x2l),
          child: EmptyState(
            title: l10n.openEmptyTitle,
            message: l10n.openEmptyBody,
          ),
        ),
      ),
      AsyncData(:final value) => SliverList.builder(
        itemCount: value.length,
        itemBuilder: (context, i) => _OpenItemRow(
          item: value[i],
          last: i == value.length - 1,
          onPressed: () => unawaited(open(value[i])),
        ),
      ),
      AsyncError(:final error) when !items.isLoading => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.x2l),
          child: ErrorState(
            message: mapError(error).message(l10n),
            onRetry: () => ref.invalidate(openItemsProvider),
          ),
        ),
      ),
      _ => const SliverToBoxAdapter(child: _OpenItemsSkeleton()),
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.textPrimary,
          backgroundColor: colors.surfaceElevated,
          strokeWidth: AtchaSpace.hairline * 1.5,
          elevation: 0,
          onRefresh: () => ref.refresh(openItemsProvider.future),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.lg,
                  AtchaSpace.sm,
                  AtchaSpace.gutter,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AtchaIconButton(
                      icon: AtchaIcons.back,
                      semanticLabel: l10n.commonClose,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.gutter,
                  AtchaSpace.lg,
                  AtchaSpace.gutter,
                  AtchaSpace.xl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.openTitle,
                          style: type.headline.copyWith(
                            color: colors.textPrimary,
                          ),
                          textScaler: AtchaType.displayScaler(context),
                        ),
                      ),
                      // The empty state says it better on its own.
                      if (items.value?.isEmpty != true) ...[
                        const SizedBox(height: AtchaSpace.sm),
                        Text(
                          l10n.openSubtitle,
                          style: type.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AtchaSpace.gutter,
                  0,
                  AtchaSpace.gutter,
                  AtchaSpace.x2l + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: content,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenItemRow extends ConsumerWidget {
  const _OpenItemRow({
    required this.item,
    required this.last,
    required this.onPressed,
  });

  final ActivityItem item;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final partner = ref.watch(sessionProvider).value?.partner?.firstName;
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    // An answer still in the outbox counts as given: optimistic, offline-safe.
    final pending = ref.watch(pendingAnswerProvider(item.id)).value;
    final mine = item.status.myAnswered || pending != null;
    final status = mine
        ? l10n.openStatusMine
        : item.status.partnerAnswered
        ? l10n.openStatusPartner(partnerName)
        : l10n.openStatusNone;
    final prompt = item.prompt.resolve(lang);

    return AtchaPressable(
      onPressed: onPressed,
      scaleOnPress: false,
      borderRadius: BorderRadius.zero,
      semanticLabel: '$prompt. $status',
      excludeChildSemantics: true,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xl),
        decoration: BoxDecoration(
          color: state.highlighted ? colors.pressOverlay : null,
          border: last
              ? null
              : Border(bottom: BorderSide(color: colors.borderSubtle)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.day != null) DateGutter(date: item.day!),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prompt,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: type.quote.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Row(
                    children: [
                      if (item.status.partnerAnswered || mine) ...[
                        Container(
                          width: AtchaSpace.sm,
                          height: AtchaSpace.sm,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.sm),
                      ],
                      Flexible(
                        child: Text(
                          status,
                          style: type.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xs),
              child: Icon(
                AtchaIcons.chevron,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: colors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenItemsSkeleton extends StatelessWidget {
  const _OpenItemsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(
                    width: AtchaSpace.x3l - AtchaSpace.sm,
                    height: AtchaSpace.x3l - AtchaSpace.sm,
                  ),
                  const SizedBox(width: AtchaSpace.lg),
                  Expanded(child: SkeletonBox.lines(2, height: AtchaSpace.lg)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
