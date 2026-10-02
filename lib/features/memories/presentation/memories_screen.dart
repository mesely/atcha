import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/text/tr_case.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../us/domain/timeline_entry.dart';
import '../../us/presentation/us_format.dart';
import '../../us/presentation/us_providers.dart';
import 'memory_providers.dart';

class MemoriesScreen extends ConsumerWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timelineState = ref.watch(usTimelineProvider);

    return AtchaPage(
      title: 'Anılar',
      maxWidth: AtchaSpace.hub,
      onRefresh: () => ref.read(usTimelineProvider.notifier).refresh(),
      actions: [
        AtchaIconButton(
          icon: AtchaIcons.add,
          onPressed: () => context.push(Routes.memoryEditor()),
        ),
      ],
      children: timelineState.when(
        data: (state) {
          final memories = state.entries.whereType<MemoryEntry>().toList();
          if (memories.isEmpty) {
            return [
              const SizedBox(height: AtchaSpace.x3l),
              EmptyState(
                art: AtchaObject.framedPicture,
                title: 'Henüz anı eklemediniz',
                body: 'Birlikte yaşadığınız güzel anları ölümsüzleştirin.',
                action: AtchaButton.primary(
                  label: 'Anı Ekle',
                  onPressed: () => context.push(Routes.memoryEditor()),
                ),
              ),
            ];
          }

          // Group by month
          final Map<DateTime, List<MemoryEntry>> byMonth = {};
          for (final memory in memories) {
            final month = DateTime(memory.day.year, memory.day.month);
            byMonth.putIfAbsent(month, () => []).add(memory);
          }
          final months = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));

          return [
            for (final month in months) ...[
              Padding(
                padding: const EdgeInsets.only(
                  top: AtchaSpace.x2l,
                  bottom: AtchaSpace.md,
                ),
                child: Text(
                  trUpper(monthTitle('tr', month)),
                  style: context.type.eyebrow.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AtchaSpace.md,
                  mainAxisSpacing: AtchaSpace.md,
                  childAspectRatio: 0.8,
                ),
                itemCount: byMonth[month]!.length,
                itemBuilder: (context, index) {
                  final memory = byMonth[month]![index];
                  return _MemoryCard(memory: memory);
                },
              ),
            ],
          ];
        },
        error: (error, _) => [
          ErrorState(
            onRetry: () => ref.read(usTimelineProvider.notifier).retry(),
          ),
        ],
        loading: () => [
          const SizedBox(height: AtchaSpace.x2l),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AtchaSpace.md,
              mainAxisSpacing: AtchaSpace.md,
              childAspectRatio: 0.8,
            ),
            itemCount: 4,
            itemBuilder: (_, __) => const SkeletonBox(
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard extends ConsumerWidget {
  const _MemoryCard({required this.memory});

  final MemoryEntry memory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoUrlAsync = memory.coverPath != null
        ? ref.watch(photoUrlProvider(memory.coverPath!))
        : null;

    return AtchaPressable(
      onPressed: () => context.push(Routes.memoryDetail(memory.id)),
      borderRadius: AtchaRadius.mdAll,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: AtchaRadius.mdAll,
              child: AnimatedContainer(
                duration: context.motion.fast,
                decoration: BoxDecoration(
                  color: context.colors.glassSurface,
                  border: Border.all(color: context.colors.glassBorder),
                ),
                foregroundDecoration: BoxDecoration(
                  color: state.highlighted
                      ? context.colors.textPrimary.withValues(alpha: 0.05)
                      : Colors.transparent,
                ),
                child: photoUrlAsync?.when(
                      data: (url) => Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _FallbackArt(memory),
                      ),
                      error: (_, __) => _FallbackArt(memory),
                      loading: () => const SkeletonBox(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ) ??
                    _FallbackArt(memory),
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            memory.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.bodyStrong.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          if (memory.photoCount > 1) ...[
            const SizedBox(height: AtchaSpace.xs),
            Row(
              children: [
                Icon(
                  AtchaIcons.image,
                  size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                  color: context.colors.textSecondary,
                ),
                const SizedBox(width: AtchaSpace.xs),
                Text(
                  '${memory.photoCount}',
                  style: context.type.caption.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FallbackArt extends StatelessWidget {
  const _FallbackArt(this.memory);

  final MemoryEntry memory;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ArtObject(
        AtchaObject.forDailyKind(memory.category.name),
        size: 48,
      ),
    );
  }
}
