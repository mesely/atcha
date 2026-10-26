import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';

final memoryResurfacingProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final couple = ref.watch(sessionProvider).value?.couple?.id;
      if (couple == null) return [];
      ref
        ..watch(pulseProvider(PulseTopic.memories))
        ..watch(pulseProvider(PulseTopic.today));
      final rows = await ref
          .watch(supabaseClientProvider)
          .rpc<List<dynamic>>('memory_resurfacing');
      return rows.map((r) => (r as Map).cast<String, dynamic>()).toList();
    }, retry: (_, _) => null);

class MemoryResurfacing extends ConsumerWidget {
  const MemoryResurfacing({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(memoryResurfacingProvider).value ?? [];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtchaSpace.xl),
        SectionHeader(
          hue: AtchaHue.memories,
          title: context.l10n.memoryResurfacingTitle,
          subtitle: context.l10n.memoryResurfacingLead,
        ),
        const SizedBox(height: AtchaSpace.md),
        for (final row in rows)
          AtchaListTile(
            leading: AtchaIcons.timeline,
            title: row['title'] as String,
            subtitle: DateFormat.yMMMMd(
              Localizations.localeOf(context).toLanguageTag(),
            ).format(DateTime.parse(row['happened_on'] as String)),
            onPressed: () => context.push(Routes.memory(row['id'] as String)),
          ),
      ],
    );
  }
}
