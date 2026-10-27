import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../discuss/presentation/discussion_labels.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../discuss/presentation/widgets/reply_choice.dart';
import '../data/together_repository.dart';
import 'talk_topic_sheet.dart';

/// A quiet invitation on a result: "Sonra konuşalım mı?". One tap opens the
/// small "Konuşalım mı?" sheet with this result already attached; once it is
/// kept, the chip says so and offers the one tap that closes it ("Konuştuk").
///
/// Shown only where a topic can be kept: a result you both opened, in a
/// thread you can talk in. Nothing for memories, nothing before the reveal.
class TalkLaterChip extends ConsumerWidget {
  const TalkLaterChip({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (activityId.startsWith('memory:')) return const SizedBox.shrink();
    final detail = ref.watch(discussionProvider(activityId)).value;
    if (detail == null ||
        !detail.canDiscuss ||
        !detail.items.any((i) => i.revealed)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final topic = detail.summary.talkTopic;
    if (topic == null) {
      return ReplyChoice(
        key: const ValueKey('talk-later'),
        label: l10n.talkLaterChip,
        icon: AtchaIcons.timer,
        hug: true,
        onPressed: () => unawaited(
          showTalkTopicSheet(
            context,
            activityId: activityId,
            itemId: detail.items.length == 1
                ? detail.items.first.item.id
                : null,
            contextTitle: discussionTitle(context, detail.summary).title,
          ),
        ),
      );
    }
    return _Kept(
      key: const ValueKey('talk-later-kept'),
      onDone: () async {
        try {
          await ref
              .read(togetherRepositoryProvider)
              .finishTalkTopic(topic.id, done: true);
          unawaited(
            ref.read(analyticsProvider).track(AnalyticsEvent.talkTopicDone),
          );
          if (context.mounted) {
            refreshTalkTopics(ref, activityId: activityId);
          }
        } on Object catch (e) {
          if (context.mounted) {
            Toast.show(
              context,
              mapError(e).message(context.l10n),
              kind: ToastKind.error,
            );
          }
        }
      },
    );
  }
}

/// "Sonraya ayrıldı" with the one tap that closes it.
class _Kept extends StatelessWidget {
  const _Kept({super.key, required this.onDone});

  final Future<void> Function() onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AtchaSpace.sm,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AtchaIcons.check,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.sage,
            ),
            const SizedBox(width: AtchaSpace.xs),
            Text(
              l10n.talkLaterSaved,
              style: context.type.footnote.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        AtchaButton.tertiary(
          key: const ValueKey('talk-later-done'),
          label: l10n.talkDone,
          compact: true,
          onPressed: () => unawaited(onDone()),
        ),
      ],
    );
  }
}
