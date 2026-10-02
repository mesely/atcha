import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/presentation/session_controller.dart';
import '../../today/presentation/widgets/hero_faces.dart';
import '../data/saved_items_repository.dart';
import '../domain/saved_item.dart';

const _pageSize = 30;
final savedItemsProvider =
    AsyncNotifierProvider<SavedItemsController, List<SavedItem>>(
      SavedItemsController.new,
      retry: (_, _) => null,
    );

class SavedItemsController extends AsyncNotifier<List<SavedItem>> {
  bool hasMore = false;
  bool loadingMore = false;

  @override
  Future<List<SavedItem>> build() async {
    final couple = ref.watch(
      sessionProvider.select((s) => s.value?.couple?.id),
    );
    if (couple == null) return const [];
    final rows = await ref
        .watch(savedItemsRepositoryProvider)
        .list(limit: _pageSize);
    hasMore = rows.length == _pageSize;
    return rows;
  }

  Future<void> more() async {
    if (!hasMore || loadingMore) return;
    loadingMore = true;
    final previous = state.value ?? const <SavedItem>[];
    try {
      final rows = await ref
          .read(savedItemsRepositoryProvider)
          .list(cursor: SavedCursor.after(previous), limit: _pageSize);
      if (!ref.mounted) return;
      hasMore = rows.length == _pageSize;
      state = AsyncData([...previous, ...rows]);
    } finally {
      loadingMore = false;
    }
  }
}

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});
  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  bool _loadingMore = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = ref.watch(savedItemsProvider);
    final session = ref.watch(sessionProvider).value;
    final you = session?.me.firstName ?? l10n.you;
    final partner = session?.partner?.firstName ?? l10n.partnerFallbackName;
    final locale = Localizations.localeOf(context).languageCode;
    final controller = ref.read(savedItemsProvider.notifier);
    Future<void> refresh() async {
      ref.invalidate(savedItemsProvider);
      await ref.read(savedItemsProvider.future);
    }

    return AtchaPage(
      title: l10n.savedTitle,
      onRefresh: refresh,
      children: [
        AtchaPageTitle(title: l10n.savedTitle, lead: l10n.savedLead),
        const SizedBox(height: AtchaSpace.xl),
        ...rows.when(
          loading: () => [SkeletonBox.lines(4)],
          error: (e, _) => [
            ErrorState(
              message: mapError(e).message(l10n),
              onRetry: () => ref.invalidate(savedItemsProvider),
            ),
          ],
          data: (items) => items.isEmpty
              ? [
                  EmptyState(
                    title: l10n.savedEmptyTitle,
                    message: l10n.savedEmptyBody,
                  ),
                ]
              : [
                  for (final saved in items) ...[
                    PaperCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Eyebrow.parts([
                            DateFormat.yMMMd(locale)
                                .format(saved.day ?? saved.savedAt),
                          ]),
                          const SizedBox(height: AtchaSpace.md),
                          Text(
                            saved.item.prompt.resolve(locale),
                            style: context.type.title3.copyWith(
                              color: context.colors.onPaper,
                            ),
                          ),
                          const SizedBox(height: AtchaSpace.xl),
                          TwoVoices(
                            item: saved.item,
                            yourName: you,
                            partnerName: partner,
                            yourText: saved.mine == null
                                ? ''
                                : answerText(
                                    context,
                                    saved.item,
                                    saved.mine!.value,
                                    answererName: you,
                                    otherName: partner,
                                  ),
                            partnerText: saved.partner == null
                                ? ''
                                : answerText(
                                    context,
                                    saved.item,
                                    saved.partner!.value,
                                    answererName: partner,
                                    otherName: you,
                                  ),
                          ),
                          const SizedBox(height: AtchaSpace.lg),
                          AtchaButton.secondary(
                            label: l10n.todayViewAnswers,
                            onPressed: () async {
                              await context.push(Routes.answer(saved.itemId));
                              if (mounted) await refresh();
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.xl),
                  ],
                  if (controller.hasMore)
                    AtchaButton.secondary(
                      label: l10n.savedMore,
                      loading: _loadingMore,
                      onPressed: _loadingMore
                          ? null
                          : () async {
                              setState(() => _loadingMore = true);
                              try {
                                await controller.more();
                              } catch (e) {
                                if (context.mounted) {
                                  Toast.show(
                                    context,
                                    mapError(e).message(l10n),
                                    kind: ToastKind.error,
                                  );
                                }
                              } finally {
                                if (mounted) {
                                  setState(() => _loadingMore = false);
                                }
                              }
                            },
                    ),
                ],
        ),
      ],
    );
  }
}
