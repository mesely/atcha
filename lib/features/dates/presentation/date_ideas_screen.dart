import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../play/presentation/play_format.dart';
import '../../play/presentation/play_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/date_ideas_repository.dart';
import '../domain/date_idea.dart';

final dateIdeasProvider =
    AsyncNotifierProvider.autoDispose<DateIdeasController, DateIdeasData>(
      DateIdeasController.new,
    );

/// Loads the ideas and keeps the saved set, toggled optimistically.
class DateIdeasController extends AsyncNotifier<DateIdeasData> {
  @override
  Future<DateIdeasData> build() {
    ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
    return ref.watch(dateIdeasRepositoryProvider).fetch();
  }

  /// Saves or forgets [id]. Reverts and rethrows when the server refuses.
  Future<void> toggle(String id) async {
    final current = state.value;
    if (current == null) return;
    final save = !current.saved.contains(id);
    state = AsyncData(
      current.withSaved(
        save ? {...current.saved, id} : ({...current.saved}..remove(id)),
      ),
    );
    try {
      await ref.read(dateIdeasRepositoryProvider).setSaved(id, saved: save);
      if (save) {
        unawaited(
          ref.read(analyticsProvider).track(AnalyticsEvent.dateIdeaSaved),
        );
      }
    } on Object {
      if (ref.mounted) {
        state = AsyncData((state.value ?? current).withSaved(current.saved));
      }
      rethrow;
    }
  }
}

String ideaTagLabel(AppLocalizations l10n, IdeaTag tag) => switch (tag) {
  IdeaTag.evde => l10n.ideasTagEvde,
  IdeaTag.disarida => l10n.ideasTagDisarida,
  IdeaTag.ucretsiz => l10n.ideasTagUcretsiz,
  IdeaTag.dusukButce => l10n.ideasTagDusukButce,
  IdeaTag.ortaButce => l10n.ideasTagOrtaButce,
  IdeaTag.kisa => l10n.ideasTagKisa,
  IdeaTag.spontane => l10n.ideasTagSpontane,
  IdeaTag.romantik => l10n.ideasTagRomantik,
  IdeaTag.eglenceli => l10n.ideasTagEglenceli,
  IdeaTag.yemek => l10n.ideasTagYemek,
  IdeaTag.kultur => l10n.ideasTagKultur,
  IdeaTag.uzakMesafe => l10n.ideasTagUzakMesafe,
};

/// Lightweight date discovery: where (at home / outside), a few facets,
/// and a way to keep an idea for later. Ideas are activities, never venues.
class DateIdeasScreen extends ConsumerStatefulWidget {
  const DateIdeasScreen({super.key});

  @override
  ConsumerState<DateIdeasScreen> createState() => _DateIdeasScreenState();
}

/// Sentinel for "every place" in the place control.
const _anyPlace = 'all';

class _DateIdeasScreenState extends ConsumerState<DateIdeasScreen> {
  IdeaTag? _place;
  final Set<IdeaTag> _filters = {};
  bool _savedOnly = false;
  String? _notice;

  Future<void> _toggle(String id) async {
    setState(() => _notice = null);
    try {
      await ref.read(dateIdeasProvider.notifier).toggle(id);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  void _clear() => setState(() {
    _place = null;
    _filters.clear();
    _savedOnly = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(dateIdeasProvider);
    final locked = ref.watch(playCatalogProvider).value?.dateIdeasLocked ?? 0;
    final data = async.value;

    final List<Widget> list;
    if (data == null) {
      list = [
        if (async.hasError && !async.isLoading)
          ErrorState(
            title: l10n.ideasLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(dateIdeasProvider),
          )
        else
          Skeleton(
            child: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  const SkeletonBox(height: 150, radius: AtchaRadius.lgAll),
                  const SizedBox(height: AtchaSpace.lg),
                ],
              ],
            ),
          ),
      ];
    } else {
      final shown = [
        for (final idea in data.ideas)
          if ((!_savedOnly || data.saved.contains(idea.id)) &&
              idea.matches(place: _place, filters: _filters))
            idea,
      ];
      list = [
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.xl),
            child: _savedOnly && _place == null && _filters.isEmpty
                ? EmptyState(
                    title: l10n.ideasSavedEmptyTitle,
                    message: l10n.ideasSavedEmptyMessage,
                  )
                : EmptyState(
                    title: l10n.ideasEmptyTitle,
                    message: l10n.ideasEmptyMessage,
                    actionLabel: l10n.ideasClearFilters,
                    onAction: _clear,
                  ),
          )
        else
          for (final idea in shown) ...[
            _IdeaCard(
              idea: idea,
              saved: data.saved.contains(idea.id),
              onToggle: () => _toggle(idea.id),
            ),
            const SizedBox(height: AtchaSpace.lg),
          ],
        if (locked > 0 && !_savedOnly) ...[
          const SizedBox(height: AtchaSpace.sm),
          AtchaListTile(
            leading: AtchaIcons.lock,
            title: l10n.ideasLocked(locked),
            onPressed: () => context.push(Routes.premium(source: 'ideas')),
            divider: false,
          ),
        ],
      ];
    }

    final savedCount = data?.saved.length ?? 0;
    return AtchaPage(
      notice: _notice,
      onRefresh: () async {
        ref.invalidate(dateIdeasProvider);
        await ref
            .read(dateIdeasProvider.future)
            .catchError(
              (Object _) => const DateIdeasData(ideas: [], saved: {}),
            );
      },
      children: [
        AtchaPageTitle(title: l10n.ideasTitle, lead: l10n.ideasLead),
        const SizedBox(height: AtchaSpace.x2l),
        SegmentedControl<String>(
          segments: [
            Segment(value: _anyPlace, label: l10n.ideasPlaceAll),
            for (final p in IdeaTag.places)
              Segment(value: p.wire, label: ideaTagLabel(l10n, p)),
          ],
          selected: _place?.wire ?? _anyPlace,
          onChanged: (v) =>
              setState(() => _place = v == _anyPlace ? null : IdeaTag.parse(v)),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            AtchaChip(
              label: savedCount == 0
                  ? l10n.ideasSavedFilter
                  : '${l10n.ideasSavedFilter} · $savedCount',
              icon: AtchaIcons.save,
              selected: _savedOnly,
              onPressed: () => setState(() => _savedOnly = !_savedOnly),
            ),
            for (final f in IdeaTag.filters)
              AtchaChip(
                label: ideaTagLabel(l10n, f),
                selected: _filters.contains(f),
                onPressed: () => setState(() {
                  if (!_filters.remove(f)) _filters.add(f);
                }),
              ),
          ],
        ),
        const SizedBox(height: AtchaSpace.x2l),
        ...list,
      ],
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({
    required this.idea,
    required this.saved,
    required this.onToggle,
  });

  final DateIdea idea;
  final bool saved;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final title = localized(context, idea.title);
    final tags = [
      for (final t in IdeaTag.display)
        if (idea.tags.contains(t)) ideaTagLabel(l10n, t),
    ];
    return AtchaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tags.isNotEmpty) ...[
            Eyebrow.parts(tags.take(3).toList()),
            const SizedBox(height: AtchaSpace.md),
          ],
          Text(
            title,
            style: type.quote.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            localized(context, idea.body),
            style: type.bodySmall.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AtchaButton.tertiary(
              label: saved ? l10n.ideasSavedState : l10n.ideasSave,
              icon: saved ? AtchaIcons.saved : AtchaIcons.save,
              compact: true,
              onPressed: onToggle,
            ),
          ),
        ],
      ),
    );
  }
}
