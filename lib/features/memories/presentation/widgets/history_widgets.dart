import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/storage/preferences.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../dates/domain/date_idea.dart';
import '../../../dates/presentation/ideas/date_ideas_controller.dart';

/// "Nasıldı?": a plan whose day has passed, with a one-tap memory filled
/// from the plan. Dismissed or turned into a memory, it does not come back.
class PastPlansPrompt extends ConsumerStatefulWidget {
  const PastPlansPrompt({super.key});

  @override
  ConsumerState<PastPlansPrompt> createState() => _PastPlansPromptState();
}

class _PastPlansPromptState extends ConsumerState<PastPlansPrompt> {
  static const _key = 'history.plans_asked';

  Set<String> _asked(WidgetRef ref) => {
    ...?ref.read(sharedPreferencesProvider).getStringList(_key),
  };

  Future<void> _done(String planId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_key, [..._asked(ref), planId]);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dateIdeasProvider).value;
    if (data == null) return const SizedBox.shrink();
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final asked = _asked(ref);
    final past = <(DatePlan, DateIdea)>[
      for (final p in data.plans.values)
        if (p.date ?? p.windowEnd case final d?
            when d.isBefore(today) &&
                d.isAfter(today.subtract(const Duration(days: 60))) &&
                !asked.contains(p.planId))
          if (data.idea(p.ideaId) case final idea?) (p, idea),
    ];
    if (past.isEmpty) return const SizedBox.shrink();
    final (plan, idea) = past.first;
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final title = idea.title.resolve(lang);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: AtFelt(
        key: ValueKey('how-was-${plan.planId}'),
        padding: const EdgeInsets.all(14),
        radius: 18,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: DateIdeaArt(idea, width: 64, maxHeight: 56),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.historyHowWas(title),
                    style: AtType.rowTitle.copyWith(color: at.ivory),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AtButton(
                        label: context.l10n.historyAddMemory,
                        kind: AtButtonKind.canvas,
                        small: true,
                        expand: false,
                        onPressed: () async {
                          await _done(plan.planId);
                          if (context.mounted) {
                            await context.push(
                              Routes.newMemoryFromPlan(plan.planId),
                            );
                          }
                        },
                      ),
                      AtLink(
                        context.l10n.historyNotNow,
                        onPressed: () => unawaited(_done(plan.planId)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
