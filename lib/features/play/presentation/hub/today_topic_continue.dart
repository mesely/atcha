import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/design.dart';
import '../../../today/presentation/today_controller.dart';
import '../../../today/presentation/widgets/today_hero.dart' show topicSticker;
import 'theme_providers.dart';

/// "Bu konuda devam" (`kesfet-devam`, 1.2): once today's question is open
/// between you, Keşfet offers its topic first, one tap from a round. The
/// evening that started on Today has somewhere to go that is about the same
/// thing (self-expansion with a shared thread: Aron et al. 2000), never a
/// random feed. Draws nothing until then, for the daily-only topic, or for a
/// topic closed to you.
class TodayTopicContinue extends ConsumerWidget {
  const TodayTopicContinue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payload = ref.watch(todayControllerProvider).value?.payload;
    final item = payload?.item;
    final packId = item?.packId;
    if (item == null || packId == null || !item.status.revealed) {
      return const SizedBox.shrink();
    }
    final pack = ref.watch(packCatalogProvider).value?.pack(packId);
    if (pack == null || pack.locked || pack.games.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    // What the day is about, as Today says it; the topic's name under it.
    final topic = payload?.topic;
    final name = l10n.exploreContinueTitle(pack.title.resolve(lang));
    final line = topic != null && topic.id == packId
        ? topic.describe(lang)
        : null;
    final title = line ?? name;
    final meta = line == null ? null : name;
    final (object, hue) = topicSticker(packId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AtchaPressable(
        key: const ValueKey('explore-continue'),
        onPressed: () => unawaited(context.push(Routes.theme(packId))),
        semanticLabel: [title, ?meta].join('. '),
        excludeChildSemantics: true,
        scaleOnPress: false,
        builder: (context, _) => AtRow(
          title: title,
          meta: meta,
          hue: hue,
          object: object,
          divider: false,
        ),
      ),
    );
  }
}
