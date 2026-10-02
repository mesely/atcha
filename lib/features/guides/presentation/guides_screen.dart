import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/play_format.dart';
import '../domain/guide.dart';
import 'guides_providers.dart';

/// Every guided activity.
class GuidesScreen extends ConsumerWidget {
  const GuidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalogAsync = ref.watch(guideCatalogProvider);
    final sessionsAsync = ref.watch(guideSessionsProvider);

    return AtchaPage(
      title: 'Rehberler', // TODO: L10n if needed or leave
      onRefresh: () async {
        ref.invalidate(guideCatalogProvider);
        ref.invalidate(guideSessionsProvider);
        await ref.read(guideCatalogProvider.future);
      },
      children: [
        catalogAsync.when(
          data: (catalog) {
            if (catalog.guides.isEmpty) {
              return EmptyState(
                title: 'Rehber bulunamadı',
                message: 'Şu anda gösterilecek rehber yok.',
              );
            }
            final sessions = sessionsAsync.valueOrNull ?? const [];
            final inProgress = sessions.where((s) => !s.completed).toList();
            return _buildContent(context, catalog, inProgress);
          },
          loading: () => const _Skeleton(),
          error: (error, stack) => ErrorState(
            title: 'Hata oluştu',
            message: 'Rehberler yüklenemedi. Lütfen tekrar deneyin.',
            onRetry: () => ref.invalidate(guideCatalogProvider),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    GuideCatalog catalog,
    List<GuideSessionSummary> sessions,
  ) {
    final firstGuide = catalog.guides.first;
    final groupedGuides = <GuideCategory, List<GuideSummary>>{};
    for (final guide in catalog.guides) {
      if (guide == firstGuide) continue;
      groupedGuides.putIfAbsent(guide.category, () => []).add(guide);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AtchaPageTitle(
          title: 'Rehberler',
          lead: 'İlişkinizi güçlendirecek pratik ve sohbetler.',
        ),
        const SizedBox(height: AtchaSpace.x3l),
        if (sessions.isNotEmpty) ...[
          _buildActiveSessions(context, sessions),
          const SizedBox(height: AtchaSpace.x3l),
        ],
        _buildHeroGuide(context, firstGuide),
        const SizedBox(height: AtchaSpace.x3l),
        for (final category in GuideCategory.values)
          if (groupedGuides[category]?.isNotEmpty == true) ...[
            _buildCategorySection(context, category, groupedGuides[category]!),
            const SizedBox(height: AtchaSpace.x3l),
          ],
      ],
    );
  }

  Widget _buildActiveSessions(
    BuildContext context,
    List<GuideSessionSummary> sessions,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('DEVAM EDENLER'),
        const SizedBox(height: AtchaSpace.lg),
        AtchaListGroup(
          children: [
            for (final session in sessions)
              AtchaListTile(
                title: localized(context, session.title),
                subtitle: 'Kaldığınız yerden devam edin',
                leading: AtchaIcons.play,
                showChevron: true,
                onPressed: () => context.push(Routes.guideSession(session.id)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroGuide(BuildContext context, GuideSummary guide) {
    return HeroCard(
      onPressed: () => context.push(Routes.guide(guide.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow.parts(['ÖNE ÇIKAN', guide.category.name.toUpperCase()], accentDot: true),
          const SizedBox(height: AtchaSpace.md),
          Center(
            child: ArtObject(
              AtchaObject.forGuideCategory(guide.category.name),
              size: 120,
              tilt: 0.1,
              glow: true,
            ),
          ),
          const SizedBox(height: AtchaSpace.xl),
          Text(
            localized(context, guide.title),
            style: context.type.title2.copyWith(color: context.colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            localized(context, guide.subtitle),
            style: context.type.body.copyWith(color: context.colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          _GuideStats(guide: guide, isHero: true),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    GuideCategory category,
    List<GuideSummary> guides,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ArtObject(
              AtchaObject.forGuideCategory(category.name),
              size: 40,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: SectionHeader(category.name.toUpperCase()),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.lg),
        AtchaListGroup(
          children: [
            for (final guide in guides)
              AtchaListTile(
                title: localized(context, guide.title),
                subtitle: localized(context, guide.subtitle),
                trailing: guide.locked
                    ? Icon(AtchaIcons.lock, size: 16, color: context.colors.textTertiary)
                    : null,
                showChevron: !guide.locked,
                onPressed: () => context.push(Routes.guide(guide.id)),
              ),
          ],
        ),
      ],
    );
  }
}

class _GuideStats extends StatelessWidget {
  const _GuideStats({required this.guide, this.isHero = false});

  final GuideSummary guide;
  final bool isHero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final color = isHero ? colors.textSecondary : colors.textTertiary;
    return Row(
      children: [
        Icon(AtchaIcons.clock, size: 16, color: color),
        const SizedBox(width: AtchaSpace.xs),
        Text('${guide.minutes} dk', style: type.caption.copyWith(color: color)),
        const SizedBox(width: AtchaSpace.lg),
        Icon(AtchaIcons.play, size: 16, color: color),
        const SizedBox(width: AtchaSpace.xs),
        Text('${guide.stepCount} adım', style: type.caption.copyWith(color: color)),
        if (guide.locked) ...[
          const Spacer(),
          Icon(AtchaIcons.lock, size: 16, color: colors.textTertiary),
        ],
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 40, width: 200),
          SizedBox(height: AtchaSpace.sm),
          SkeletonBox(height: 20, width: 300),
          SizedBox(height: AtchaSpace.x3l),
          SkeletonBox(height: 300, radius: AtchaRadius.lgAll),
          SizedBox(height: AtchaSpace.x3l),
          SkeletonBox(height: 30, width: 120),
          SizedBox(height: AtchaSpace.md),
          SkeletonBox(height: 80, radius: AtchaRadius.mdAll),
          SizedBox(height: AtchaSpace.sm),
          SkeletonBox(height: 80, radius: AtchaRadius.mdAll),
        ],
      ),
    );
  }
}
