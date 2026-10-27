import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../data/answer_outbox.dart';
import '../data/answer_repository.dart';
import '../domain/activity_item.dart';
import 'widgets/answer_frame.dart';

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
    final at = context.at;
    final items = ref.watch(openItemsProvider);

    Future<void> open(ActivityItem item) async {
      await context.push(Routes.answer(item.id));
      ref.invalidate(openItemsProvider);
    }

    final Widget content = switch (items) {
      AsyncData(:final value) when value.isEmpty => const _OpenEmpty(),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in value.indexed)
            _OpenItemRow(
              item: item,
              last: i == value.length - 1,
              onPressed: () => unawaited(open(item)),
            ),
        ],
      ),
      AsyncError(:final error) when !items.isLoading => AtPaper(
        padding: const EdgeInsets.fromLTRB(26, 26, 26, 24),
        tapes: const [AtTapeSpec(AtHue.coral, right: 34, top: -12, tilt: 4)],
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AtObject('bell', AtHue.coral, size: 58),
              const SizedBox(height: 22),
              Text(l10n.errorTitle, style: AtType.h3.copyWith(color: at.ink)),
              const SizedBox(height: 8),
              Text(
                mapError(error).message(l10n),
                style: AtType.small.copyWith(color: at.ink2),
              ),
              const SizedBox(height: 22),
              AtButton(
                label: l10n.commonRetry,
                onPressed: () => ref.invalidate(openItemsProvider),
              ),
            ],
          ),
        ),
      ),
      _ => const _OpenItemsSkeleton(),
    };

    return Scaffold(
      body: AnswerChrome(
        bar: AnswerTopBar(
          onBack: () => unawaited(Navigator.of(context).maybePop()),
          backLabel: l10n.commonClose,
        ),
        child: AtchaRefresh(
          onRefresh: () => ref.refresh(openItemsProvider.future),
          child: AnswerPage(
            top: 16,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.openTitle,
                  style: AtType.h2.copyWith(color: at.ivory),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              // The empty state says it better on its own.
              if (items.value?.isEmpty != true) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.openSubtitle,
                  style: AtType.small.copyWith(color: at.ivory2),
                ),
              ],
              SizedBox(height: items.value?.isEmpty == true ? 56 : 18),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenEmpty extends StatelessWidget {
  const _OpenEmpty();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 26),
      tapes: const [AtTapeSpec(AtHue.sage, right: 34, top: -12, tilt: 4)],
      under: const [AtPeek(size: 92, top: -62, left: 96)],
      child: Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtObject('sprout', AtHue.sage, size: 58),
            const SizedBox(height: 22),
            Text(
              l10n.openEmptyTitle,
              style: AtType.h3.copyWith(color: at.ink),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.openEmptyBody,
              style: AtType.small.copyWith(color: at.ink2),
            ),
          ],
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
    final l10n = context.l10n;
    final at = context.at;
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
    final day = item.day;
    final tone = at.hue(AtHue.kraft);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AtRow(
      title: prompt,
      meta: status,
      divider: !last,
      leading: day == null
          ? null
          : Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: tone.felt,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${day.day}',
                    textScaler: TextScaler.noScaling,
                    style: AtType.lead.copyWith(
                      fontSize: 19,
                      height: 1,
                      color: at.ivory,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat.MMM(locale).format(day),
                    textScaler: TextScaler.noScaling,
                    style: AtType.cap.copyWith(
                      fontSize: 10,
                      height: 1,
                      color: tone.ink,
                    ),
                  ),
                ],
              ),
            ),
      onPressed: onPressed,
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
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 46, height: 46),
                  const SizedBox(width: 12),
                  Expanded(child: SkeletonBox.lines(2, height: AtchaSpace.lg)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
