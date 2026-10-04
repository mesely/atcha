import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_format.dart';
import '../../us/presentation/widgets/biz_sections.dart';
import '../domain/saved_item.dart';
import 'saved_providers.dart';

/// How long a removed card offers "Geri al" before it is gone for good.
const savedUndoWindow = Duration(seconds: 6);

/// Kaydedilenler: the reveals you kept, as a stack of paper cards. Each one
/// holds the question and both answers with your faces; either of you can
/// take one out, with a moment to undo it.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

/// A card taken out a moment ago, still offering undo at its old place.
class _Removed {
  _Removed(this.item, this.index, this.timer);
  final SavedItem item;
  final int index;
  final Timer timer;
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  final Map<String, _Removed> _removed = {};

  @override
  void dispose() {
    for (final r in _removed.values) {
      r.timer.cancel();
    }
    super.dispose();
  }

  Future<void> _unsave(SavedItem saved) async {
    unawaited(AtchaHaptics.light());
    final controller = ref.read(savedItemsProvider.notifier);
    try {
      final index = await controller.unsave(saved);
      if (!mounted) return;
      setState(() {
        _removed[saved.id] = _Removed(
          saved,
          index,
          Timer(savedUndoWindow, () {
            if (mounted) setState(() => _removed.remove(saved.id));
          }),
        );
      });
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.savedRemoved,
          Directionality.of(context),
        ),
      );
    } on Object catch (e) {
      if (mounted) _toastError(e);
    }
  }

  Future<void> _undo(_Removed removed) async {
    removed.timer.cancel();
    setState(() => _removed.remove(removed.item.id));
    try {
      await ref
          .read(savedItemsProvider.notifier)
          .restore(removed.item, removed.index);
    } on Object catch (e) {
      if (mounted) _toastError(e);
    }
  }

  void _toastError(Object e) => Toast.show(
    context,
    mapError(e).message(context.l10n),
    kind: ToastKind.error,
  );

  Future<void> _loadMore() async {
    try {
      await ref.read(savedItemsProvider.notifier).loadMore();
    } on Object catch (e) {
      if (mounted) _toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(savedItemsProvider);
    final session = ref.watch(sessionProvider).value;
    final you = session?.me.firstName ?? l10n.you;
    final partner = session?.partner?.firstName ?? l10n.partnerFallbackName;
    final yourImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);

    Future<void> refresh() async {
      ref.invalidate(savedItemsProvider);
      await ref
          .read(savedItemsProvider.future)
          .catchError((Object _) => const SavedItemsState());
    }

    final data = state.value;
    final List<Widget> body;
    if (data == null) {
      body = [
        if (state.hasError && !state.isLoading)
          ErrorState(
            message: mapError(state.error!).message(l10n),
            onRetry: () => ref.invalidate(savedItemsProvider),
          )
        else ...[
          for (var i = 0; i < 2; i++) ...[
            const Skeleton(
              child: SkeletonBox(height: 260, radius: AtchaRadius.lgAll),
            ),
            const SizedBox(height: AtchaSpace.xl),
          ],
        ],
      ];
    } else if (data.items.isEmpty && _removed.isEmpty) {
      body = [
        const SizedBox(height: AtchaSpace.x2l),
        EmptyState(
          art: const AtchaEmptyStateArt(
            AtchaArtwork.savedEmpty,
            maxHeight: 150,
            fallback: AtchaScene(
              AtchaIllustration.emptySavedAnswers,
              height: 150,
            ),
          ),
          title: l10n.savedEmptyTitle,
          message: l10n.savedEmptyBody,
          centered: true,
        ),
      ];
    } else {
      // Cards in order, with each removed one's undo strip at its old place.
      final slots = <Widget>[
        for (final (i, s) in data.items.indexed)
          _SavedCard(
            key: ValueKey(s.id),
            saved: s,
            tilt: i.isEven ? -0.006 : 0.005,
            yourName: you,
            partnerName: partner,
            yourImage: yourImage,
            partnerImage: partnerImage,
            onUnsave: () => _unsave(s),
            onOpen: () => context.push(Routes.answer(s.itemId)),
          ),
      ];
      final pending = _removed.values.toList()
        ..sort((a, b) => a.index.compareTo(b.index));
      for (final r in pending) {
        slots.insert(
          r.index.clamp(0, slots.length),
          _UndoStrip(
            key: ValueKey('undo-${r.item.id}'),
            onUndo: () => _undo(r),
          ),
        );
      }
      body = [
        Text(
          l10n.savedCount(data.items.length),
          style: context.type.footnote.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        for (final w in slots) ...[w, const SizedBox(height: AtchaSpace.xl)],
        if (data.hasMore)
          AtchaButton.secondary(
            label: l10n.savedMore,
            loading: data.loadingMore,
            onPressed: data.loadingMore ? null : _loadMore,
          ),
      ];
    }

    // The large page title below names the page; a top-bar title would
    // repeat it.
    return AtchaPage(
      onRefresh: refresh,
      children: [
        AtchaPageTitle(title: l10n.savedTitle, lead: l10n.savedLead),
        const SizedBox(height: AtchaSpace.xl),
        ...body,
      ],
    );
  }
}

/// One kept reveal on paper: what it was and when, the question, both
/// answers with your faces, who kept it, and the way back to it.
class _SavedCard extends StatelessWidget {
  const _SavedCard({
    super.key,
    required this.saved,
    required this.tilt,
    required this.yourName,
    required this.partnerName,
    required this.onUnsave,
    required this.onOpen,
    this.yourImage,
    this.partnerImage,
  });

  final SavedItem saved;
  final double tilt;
  final String yourName;
  final String partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final VoidCallback onUnsave;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final item = saved.item;
    final mine = saved.mine == null
        ? ''
        : answerText(
            context,
            item,
            saved.mine!.value,
            answererName: yourName,
            otherName: partnerName,
          );
    final theirs = saved.partner == null
        ? ''
        : answerText(
            context,
            item,
            saved.partner!.value,
            answererName: partnerName,
            otherName: yourName,
          );
    final by = saved.savedByMe
        ? l10n.timelineIdeaSavedByMe
        : l10n.timelineIdeaSavedByPartner(partnerName);
    final kind = savedKindLabel(l10n, saved.kind.name);
    final date = longDate(
      locale,
      saved.day ?? saved.revealedAt ?? saved.savedAt,
    );

    return PaperCard(
      tilt: tilt,
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.md,
        AtchaSpace.sm,
        AtchaSpace.md,
      ),
      child: Builder(
        builder: (context) {
          final type = context.type;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Eyebrow.parts([kind, date])),
                  AtchaIconButton(
                    icon: AtchaIcons.bookmarkFill,
                    semanticLabel: l10n.savedUnsave,
                    selected: true,
                    onPressed: onUnsave,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AtchaSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.prompt.resolve(lang),
                      style: type.title3.copyWith(color: context.ink),
                    ),
                    const SizedBox(height: AtchaSpace.lg),
                    SavedVoice(
                      name: yourName,
                      role: AvatarRole.you,
                      image: yourImage,
                      text: mine,
                      maxLines: 8,
                    ),
                    const SizedBox(height: AtchaSpace.md),
                    SavedVoice(
                      name: partnerName,
                      role: AvatarRole.partner,
                      image: partnerImage,
                      text: theirs,
                      maxLines: 8,
                    ),
                    const SizedBox(height: AtchaSpace.lg),
                    Container(
                      height: AtchaSpace.hairline,
                      color: context.hairline,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      by,
                      style: type.caption.copyWith(color: context.inkTertiary),
                    ),
                  ),
                  AtchaButton.tertiary(
                    label: l10n.savedOpen,
                    trailingIcon: AtchaIcons.chevron,
                    onPressed: onOpen,
                    compact: true,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Where a card was a moment ago: one line and "Geri al".
class _UndoStrip extends StatelessWidget {
  const _UndoStrip({super.key, required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    final icon = Icon(
      AtchaIcons.bookmark,
      size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
      color: context.colors.textTertiary,
    );
    final message = Text(
      l10n.savedRemoved,
      style: context.type.subhead.copyWith(color: context.colors.textSecondary),
    );
    final action = AtchaButton.tertiary(
      label: l10n.savedUndo,
      icon: AtchaIcons.restore,
      onPressed: onUndo,
      compact: true,
    );
    return GlassSurface(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AtchaSpace.lg,
        AtchaSpace.xs,
        AtchaSpace.xs,
        AtchaSpace.xs,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                message,
                Row(children: [icon, const Spacer(), action]),
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: AtchaSpace.sm),
                Expanded(child: message),
                action,
              ],
            ),
    );
  }
}
