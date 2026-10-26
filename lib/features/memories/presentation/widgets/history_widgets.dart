import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../../../core/storage/preferences.dart';
import '../../../../core/text/tr_case.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../dates/domain/date_idea.dart';
import '../../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../data/history_repository.dart';

/// One Geçmiş day: how alike you were, what you learned about each other,
/// and what you finished. Every part opens what it summarises.
class HistoryDayCard extends StatelessWidget {
  const HistoryDayCard({
    super.key,
    required this.day,
    required this.partnerName,
    this.partnerImage,
  });

  final HistoryDay day;
  final String partnerName;
  final ImageProvider? partnerImage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final structured = day.same + day.different;
    final summary = structured > 0
        ? (context.l10n.historyAnswersAlikeDifferent(
            structured,
            day.same,
            day.different,
          ))
        : day.answered > 0
        ? (context.l10n.historyOpenedAnswersTogether(day.answered))
        : null;
    final learned = day.learned;
    return GlassSurface(
      key: ValueKey(
        'history-day-${day.day.toIso8601String().substring(0, 10)}',
      ),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(DateFormat.MMMMEEEEd(locale).format(day.day)),
          if (summary != null) ...[
            const SizedBox(height: AtchaSpace.sm),
            Row(
              children: [
                if (structured > 0) ...[
                  _Split(same: day.same, different: day.different),
                  const SizedBox(width: AtchaSpace.md),
                ],
                Expanded(
                  child: Text(
                    summary,
                    style: type.subhead.copyWith(color: colors.textPrimary),
                  ),
                ),
              ],
            ),
          ],
          if (learned != null) ...[
            const SizedBox(height: AtchaSpace.md),
            AtchaPressable(
              semanticLabel: context.l10n.historyWhatLearned(learned.text),
              onPressed: () => unawaited(
                context.push(
                  Routes.discussion(learned.activityId, recap: true),
                ),
              ),
              builder: (context, state) => Container(
                padding: const EdgeInsets.all(AtchaSpace.md),
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.mdAll,
                  color: colors.rose.withValues(alpha: 0.08),
                  border: Border(
                    left: BorderSide(color: colors.rose, width: 3),
                  ),
                ),
                // The question, then the answer under it, in one box.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      learned.prompt.resolve(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.subhead.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.sm),
                    Row(
                      children: [
                        Avatar(
                          initial: partnerName,
                          role: AvatarRole.partner,
                          image: partnerImage,
                          size: 24,
                        ),
                        const SizedBox(width: AtchaSpace.sm),
                        Flexible(
                          child: Text(
                            localUpper(
                              context,
                              context.l10n.historyAnswerLabel,
                            ),
                            style: type.overline.copyWith(color: colors.rose),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AtchaSpace.xs),
                    Text(
                      '“${learned.text}”',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: type.body.copyWith(
                        color: colors.textPrimary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (day.questionActivities.isNotEmpty ||
              day.activities.isNotEmpty ||
              day.solo.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.md),
            Wrap(
              spacing: AtchaSpace.sm,
              runSpacing: AtchaSpace.sm,
              children: [
                for (final id in day.questionActivities.take(1))
                  _Chip(
                    icon: AtchaIcons.today,
                    label: context.l10n.historyQuestionDay,
                    onPressed: () => unawaited(
                      context.push(Routes.discussion(id, recap: true)),
                    ),
                  ),
                for (final a in day.activities)
                  _Chip(
                    icon: switch (a.category) {
                      'guide' => AtchaIcons.guides,
                      'quiz' => AtchaIcons.sparkle,
                      _ => AtchaIcons.explore,
                    },
                    label: a.title.resolve(lang),
                    onPressed: () => unawaited(
                      context.push(Routes.discussion(a.id, recap: true)),
                    ),
                  ),
                for (final s in day.solo)
                  _Chip(
                    icon: AtchaIcons.us,
                    label: context.l10n.historyOnePhoneAlike(
                      s.same,
                      s.different,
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

/// Alike vs different as a small two-tone ring.
class _Split extends StatelessWidget {
  const _Split({required this.same, required this.different});

  final int same;
  final int different;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = same + different;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 40,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: total == 0 ? 0 : same / total,
              strokeWidth: 5,
              color: colors.sage,
              backgroundColor: colors.rose.withValues(alpha: 0.55),
            ),
            Center(
              child: Text(
                '$same',
                style: context.type.footnote.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final chip = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.md,
        vertical: AtchaSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.pillAll,
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.textSecondary),
          const SizedBox(width: AtchaSpace.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.footnote.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
    if (onPressed == null) return chip;
    return AtchaPressable(
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      onPressed: onPressed,
      builder: (context, state) => chip,
    );
  }
}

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
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final title = idea.title.resolve(lang);
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.lg),
      child: GlassSurface(
        key: ValueKey('how-was-${plan.planId}'),
        padding: const EdgeInsets.all(AtchaSpace.md),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AtchaRadius.mdAll,
              child: DateIdeaArt(idea, width: 64, maxHeight: 56),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.historyHowWas(title),
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Wrap(
                    spacing: AtchaSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AtchaButton.secondary(
                        label: context.l10n.historyAddMemory,
                        compact: true,
                        onPressed: () async {
                          await _done(plan.planId);
                          if (context.mounted) {
                            await context.push(
                              Routes.newMemoryFromPlan(plan.planId),
                            );
                          }
                        },
                      ),
                      AtchaButton.tertiary(
                        label: context.l10n.historyNotNow,
                        compact: true,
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

/// "Hilal hakkında öğrendiğin": one thing your partner told you, kept the
/// size of a memory tile so neither side of Geçmiş outweighs the other.
class LearnedTile extends StatelessWidget {
  const LearnedTile({
    super.key,
    required this.learned,
    required this.day,
    required this.partnerName,
  });

  final HistoryLearned learned;
  final DateTime day;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    const radius = BorderRadius.all(Radius.circular(5));
    final long = learned.text.length > 90;
    return AtchaPressable(
      key: ValueKey('learned-${learned.activityId}'),
      semanticLabel:
          '${context.l10n.historyLearnedAbout(partnerName)}: ${learned.text}',
      excludeChildSemantics: true,
      borderRadius: radius,
      pressScale: context.motion.pressScaleSubtle,
      onPressed: () => unawaited(
        context.push(Routes.discussion(learned.activityId, recap: true)),
      ),
      // One card holds the whole moment: the day, the question, then the
      // answer under a small "Cevap" label. Nothing hangs outside it.
      builder: (context, state) => AspectRatio(
        aspectRatio: 0.86,
        child: Container(
          padding: const EdgeInsets.all(AtchaSpace.md),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.rose.withValues(alpha: 0.22),
                colors.rose.withValues(alpha: 0.06),
              ],
            ),
            border: Border.all(color: colors.rose.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AtchaIcons.sparkleFill, size: 14, color: colors.rose),
                  const SizedBox(width: AtchaSpace.xs),
                  Expanded(
                    child: Text(
                      DateFormat.MMMMd(locale).format(day),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                learned.prompt.resolve(lang),
                key: const ValueKey('learned-question'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.subhead.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                localUpper(context, context.l10n.historyAnswerLabel),
                style: type.overline.copyWith(color: colors.rose),
              ),
              const SizedBox(height: AtchaSpace.xxs),
              Expanded(
                child: Text(
                  '“${learned.text}”',
                  key: const ValueKey('learned-answer'),
                  maxLines: long ? 4 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: (long ? type.subhead : type.headline).copyWith(
                    color: colors.textPrimary,
                    fontStyle: FontStyle.italic,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
