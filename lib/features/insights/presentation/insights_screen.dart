import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../data/insights_repository.dart';
import '../domain/insights_overview.dart';

final insightsOverviewProvider = FutureProvider.autoDispose<InsightsOverview>((ref) {
  return ref.watch(insightsRepositoryProvider).fetchOverview();
});

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(insightsOverviewProvider);
    final l10n = context.l10n;

    return AtchaPage(
      title: 'İstatistikler',
      maxWidth: AtchaSpace.hub,
      onRefresh: () => ref.refresh(insightsOverviewProvider.future),
      children: state.when(
        data: (insights) {
          if (insights.isEmpty) {
            return [
              const SizedBox(height: AtchaSpace.x3l),
              EmptyState(
                art: AtchaObject.telescope,
                title: 'Henüz yeterli veri yok',
                body: 'Birlikte daha fazla soru yanıtladıkça burada istatistiklerinizi görebileceksiniz.',
              ),
            ];
          }

          final locale = Localizations.localeOf(context).toLanguageTag();

          return [
            AtchaPageTitle(
              eyebrow: Eyebrow.text('BİRLİKTE'),
              title: 'İstatistikler',
            ),
            const SizedBox(height: AtchaSpace.x2l),
            
            _StatRow(
              items: [
                _StatItem(
                  value: '${insights.totals.answeredTogether}',
                  label: 'Soru',
                  art: AtchaObject.thoughtBalloon,
                ),
                _StatItem(
                  value: '${insights.totals.memories}',
                  label: 'Anı',
                  art: AtchaObject.framedPicture,
                ),
              ],
            ),
            
            if (insights.themesOverall.isNotEmpty) ...[
              const SizedBox(height: AtchaSpace.x3l),
              SectionHeader(title: 'En Çok Konuşulanlar'),
              const SizedBox(height: AtchaSpace.md),
              ...insights.themesOverall.map((theme) => Padding(
                padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
                child: AtchaListTile(
                  leadingArt: AtchaObject.forPack(theme.packId),
                  title: theme.title.resolve(locale),
                  value: '${theme.count} soru',
                ),
              )),
            ],

            if (insights.learned.count > 0) ...[
              const SizedBox(height: AtchaSpace.x3l),
              SectionHeader(title: 'Yeni Keşfedilenler'),
              const SizedBox(height: AtchaSpace.md),
              AtchaCard(
                padding: const EdgeInsets.all(AtchaSpace.lg),
                child: Row(
                  children: [
                    const ArtObject(AtchaObject.lightBulb, size: 48),
                    const SizedBox(width: AtchaSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Birbiriniz hakkında ${insights.learned.count} yeni şey öğrendiniz!',
                            style: context.type.bodyStrong.copyWith(color: context.colors.textPrimary),
                          ),
                          if (insights.learned.recent.isNotEmpty) ...[
                            const SizedBox(height: AtchaSpace.xs),
                            Text(
                              insights.learned.recent.first.prompt.resolve(locale),
                              style: context.type.caption.copyWith(color: context.colors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ];
        },
        error: (error, _) => [
          ErrorState(
            onRetry: () => ref.invalidate(insightsOverviewProvider),
          ),
        ],
        loading: () => [
          const SizedBox(height: AtchaSpace.x3l),
          const SkeletonBox(width: double.infinity, height: 100),
          const SizedBox(height: AtchaSpace.x2l),
          const SkeletonBox(width: double.infinity, height: 200),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.items});

  final List<_StatItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: AtchaSpace.md),
          Expanded(child: items[i]),
        ],
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.art,
  });

  final String value;
  final String label;
  final AtchaObject art;

  @override
  Widget build(BuildContext context) {
    return AtchaCard(
      padding: const EdgeInsets.symmetric(
        vertical: AtchaSpace.xl,
        horizontal: AtchaSpace.md,
      ),
      child: Column(
        children: [
          ArtObject(art, size: 48),
          const SizedBox(height: AtchaSpace.md),
          Text(
            value,
            style: context.type.display.copyWith(
              color: context.colors.textPrimary,
              height: 1.1,
            ),
          ),
          Text(
            label,
            style: context.type.caption.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
