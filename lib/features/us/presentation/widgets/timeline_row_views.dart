import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../memories/presentation/widgets/memory_photos.dart';
import '../../domain/milestones.dart';
import '../../domain/timeline_entry.dart';
import '../../domain/timeline_rows.dart';
import '../../domain/us_catalog.dart';
import '../us_format.dart';

/// Width of the date column.
const double timelineGutterWidth = DateGutter.defaultWidth;

/// From this text scale up, the date moves above the entry instead of
/// beside it, so the content column keeps a readable measure.
const double timelineStackedTextScale = 1.5;

/// Memory covers are a wide band: present, but lighter than the words.
const double _coverAspectRatio = 2;

/// Body text of a memory is a teaser; the memory itself holds the rest.
const int _memoryBodyLines = 3;

/// Pressed content dims rather than tints: entries sit on the page, not in
/// boxes.
const double _pressedOpacity = 0.6;

bool _stacked(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) >= timelineStackedTextScale;

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String _language(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// Renders one [UsRow].
class TimelineRowView extends StatelessWidget {
  const TimelineRowView({
    super.key,
    required this.row,
    required this.catalog,
    required this.onOpenAnswers,
    this.partnerName,
    this.onOpenMemory,
    this.onOpenGame,
    this.onOpenIdeas,
  });

  final UsRow row;
  final UsCatalog catalog;
  final String? partnerName;
  final ValueChanged<String> onOpenAnswers;

  /// Opens a memory by id.
  final ValueChanged<String>? onOpenMemory;

  /// Opens a finished round by its activity id.
  final ValueChanged<String>? onOpenGame;

  /// Opens the date ideas (a saved idea's entry).
  final VoidCallback? onOpenIdeas;

  @override
  Widget build(BuildContext context) => switch (row) {
    MonthHeaderRow(:final month) => _MonthHeader(month: month),
    InsightsRow(:final facts) => _InsightsBlock(
      sentences: [
        for (final f in facts)
          insightSentence(context.l10n, f, _language(context)),
      ],
    ),
    EntryRow(:final entry, :final showDate) => _EntryFrame(
      day: entry.day,
      showDate: showDate,
      child: switch (entry) {
        final AnswerEntry e => _AnswerContent(
          entry: e,
          onOpen: () => onOpenAnswers(e.id),
        ),
        final GameEntry e => _GameContent(
          entry: e,
          catalog: catalog,
          onOpen: onOpenGame == null ? null : () => onOpenGame!(e.id),
        ),
        final MemoryEntry e => _MemoryContent(
          entry: e,
          partnerName: partnerName,
          onOpen: onOpenMemory == null ? null : () => onOpenMemory!(e.id),
        ),
        final IdeaEntry e => _IdeaContent(
          entry: e,
          partnerName: partnerName,
          onOpen: onOpenIdeas,
        ),
      },
    ),
    MilestoneRow(:final milestone, :final accent, :final followsMilestone) =>
      _MilestoneView(
        milestone: milestone,
        accent: accent,
        sharesRule: followsMilestone,
        onOpenAnswers: onOpenAnswers,
      ),
  };
}

/// "EKİM 2026": space above it, no rule. Milestones already draw the
/// timeline's hairlines; a second set would turn the page into a grid.
class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final title = monthTitle(_locale(context), month);
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.x3l),
      child: Semantics(
        header: true,
        label: title,
        excludeSemantics: true,
        child: Eyebrow(title, color: context.colors.textPrimary),
      ),
    );
  }
}

/// "Bu ay": a short paragraph of plain facts. The first sentence leads in
/// the serif; the rest follow quietly. No numbers in boxes, no charts.
class _InsightsBlock extends StatelessWidget {
  const _InsightsBlock({required this.sentences});

  final List<String> sentences;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xl),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(context.l10n.insightThisMonth),
            const SizedBox(height: AtchaSpace.md),
            Text(
              sentences.first,
              style: type.quote.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
            for (final s in sentences.skip(1)) ...[
              const SizedBox(height: AtchaSpace.sm),
              Text(s, style: type.body.copyWith(color: colors.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Date column on the left, content on the right; above at large text.
class _EntryFrame extends StatelessWidget {
  const _EntryFrame({
    required this.day,
    required this.showDate,
    required this.child,
  });

  final DateTime day;
  final bool showDate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = showDate ? AtchaSpace.x2l : AtchaSpace.xl;
    if (_stacked(context)) {
      return Padding(
        padding: EdgeInsets.only(top: top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDate) ...[
              ExcludeSemantics(
                child: Eyebrow(
                  dayMonth(_locale(context), day),
                  color: context.colors.textPrimary,
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
            ],
            child,
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: timelineGutterWidth,
            child: showDate
                // The month is the section's header already: the gutter
                // gives the weekday instead.
                ? ExcludeSemantics(
                    child: DateGutter(date: day, showWeekday: true),
                  )
                : null,
          ),
          const SizedBox(width: AtchaSpace.lg),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A whole entry as one tap target that dims while pressed.
class _PressableEntry extends StatelessWidget {
  const _PressableEntry({
    required this.onPressed,
    required this.semanticLabel,
    required this.child,
    this.semanticHint,
  });

  final VoidCallback onPressed;
  final String semanticLabel;
  final String? semanticHint;
  final Widget child;

  @override
  Widget build(BuildContext context) => AtchaPressable(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticHint: semanticHint,
    excludeChildSemantics: true,
    borderRadius: AtchaRadius.smAll,
    builder: (context, state) => AnimatedOpacity(
      duration: context.motion.fast,
      opacity: state.pressed ? _pressedOpacity : 1,
      child: child,
    ),
  );
}

class _AnswerContent extends StatelessWidget {
  const _AnswerContent({required this.entry, required this.onOpen});

  final AnswerEntry entry;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final prompt = entry.prompt.resolve(_language(context));
    final tone = toneLabel(l10n, entry.tone);
    final status = l10n.timelineBothAnswered;
    return _PressableEntry(
      onPressed: onOpen,
      semanticLabel: [
        longDate(_locale(context), entry.day),
        '${l10n.timelineDailyQuestion}, $tone',
        prompt,
        status,
      ].join('. '),
      semanticHint: l10n.timelineOpenAnswersHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow.parts([l10n.timelineDailyQuestion, tone]),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            prompt,
            style: type.quote.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: AtchaSpace.md),
          Row(
            children: [
              Flexible(
                child: Text(
                  status,
                  style: type.caption.copyWith(color: colors.textTertiary),
                ),
              ),
              const SizedBox(width: AtchaSpace.xs),
              Icon(
                AtchaIcons.forward,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: colors.textTertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GameContent extends StatelessWidget {
  const _GameContent({required this.entry, required this.catalog, this.onOpen});

  final GameEntry entry;
  final UsCatalog catalog;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = _language(context);
    final title =
        catalog.gameTypes[entry.gameTypeId]?.resolve(lang) ?? l10n.timelineGame;
    final pack = entry.packId == null
        ? null
        : catalog.packs[entry.packId]?.resolve(lang);
    final count = l10n.timelineGameQuestions(entry.total);
    final eyebrow = [l10n.timelineGame, ?pack];
    final label = [
      longDate(_locale(context), entry.day),
      eyebrow.join(', '),
      title,
      count,
    ].join('. ');
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow.parts(eyebrow),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          title,
          style: type.quote.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(count, style: type.caption.copyWith(color: colors.textTertiary)),
      ],
    );
    if (onOpen == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: content,
      );
    }
    return _PressableEntry(
      onPressed: onOpen!,
      semanticLabel: label,
      child: content,
    );
  }
}

class _MemoryContent extends StatelessWidget {
  const _MemoryContent({required this.entry, this.partnerName, this.onOpen});

  final MemoryEntry entry;
  final String? partnerName;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final category = memoryCategoryLabel(l10n, entry.category);
    final eyebrow = [l10n.timelineMemory, ?category];
    final author = entry.createdByMe
        ? l10n.timelineMemoryByMe
        : l10n.timelineMemoryByPartner(partnerName ?? l10n.partnerFallbackName);
    final meta = [author, ?entry.locationLabel].join('  ·  ');
    final label = [
      longDate(_locale(context), entry.day),
      eyebrow.join(', '),
      entry.title,
      ?entry.body,
      meta,
    ].join('. ');
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow.parts(eyebrow),
        const SizedBox(height: AtchaSpace.md),
        if (entry.photoCount > 0) ...[
          if (entry.coverPath case final path?)
            StoredPhoto(
              path: path,
              semanticLabel: l10n.timelineMemoryPhoto(entry.title),
              aspectRatio: _coverAspectRatio,
            )
          else
            MediaTile(
              semanticLabel: l10n.timelineMemoryPhoto(entry.title),
              aspectRatio: _coverAspectRatio,
            ),
          const SizedBox(height: AtchaSpace.md),
        ],
        Text(
          entry.title,
          style: type.quote.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        if (entry.body case final body?) ...[
          const SizedBox(height: AtchaSpace.xs),
          Text(
            body,
            maxLines: _memoryBodyLines,
            overflow: TextOverflow.ellipsis,
            style: type.bodySmall.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: AtchaSpace.md),
        _MemoryMeta(author: author, location: entry.locationLabel),
      ],
    );
    if (onOpen == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: content,
      );
    }
    return _PressableEntry(
      onPressed: onOpen!,
      semanticLabel: label,
      child: content,
    );
  }
}

class _IdeaContent extends StatelessWidget {
  const _IdeaContent({required this.entry, this.partnerName, this.onOpen});

  final IdeaEntry entry;
  final String? partnerName;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final title = entry.title.resolve(_language(context));
    final by = entry.savedByMe
        ? l10n.timelineIdeaSavedByMe
        : l10n.timelineIdeaSavedByPartner(
            partnerName ?? l10n.partnerFallbackName,
          );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(l10n.timelineIdea),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          title,
          style: type.quote.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(by, style: type.caption.copyWith(color: colors.textTertiary)),
      ],
    );
    final label = [
      longDate(_locale(context), entry.day),
      l10n.timelineIdea,
      title,
      by,
    ].join('. ');
    if (onOpen == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: content,
      );
    }
    return _PressableEntry(
      onPressed: onOpen!,
      semanticLabel: label,
      child: content,
    );
  }
}

class _MilestoneView extends StatelessWidget {
  const _MilestoneView({
    required this.milestone,
    required this.accent,
    required this.onOpenAnswers,
    this.sharesRule = false,
  });

  final Milestone milestone;
  final bool accent;
  final ValueChanged<String> onOpenAnswers;

  /// Follows another milestone: draw no rule above and sit right under the
  /// previous one's rule.
  final bool sharesRule;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = _locale(context);
    final numeral = milestoneNumeral(l10n, milestone);
    final label = milestoneLabel(l10n, milestone);
    final quote = milestone.quote?.resolve(_language(context));
    final quoteDay = milestone.quoteDay;
    final sentence = [
      l10n.milestoneSemantics(numeral, label, longDate(locale, milestone.date)),
      if (quote != null) l10n.quoted(quote),
    ].join('. ');
    final entry = MilestoneEntry(
      numeral: numeral,
      label: label,
      // A quoted milestone is dated by its quote; otherwise by itself.
      date: quote == null ? longDate(locale, milestone.date) : null,
      quote: quote,
      quoteAttribution: quote == null || quoteDay == null
          ? null
          : longDate(locale, quoteDay),
      accent: accent,
      ruleAbove: !sharesRule,
    );
    final itemId = milestone.itemId;
    return Padding(
      padding: EdgeInsets.only(top: sharesRule ? 0 : AtchaSpace.x2l),
      child: itemId == null
          ? Semantics(
              container: true,
              label: sentence,
              excludeSemantics: true,
              child: entry,
            )
          : _PressableEntry(
              onPressed: () => onOpenAnswers(itemId),
              semanticLabel: sentence,
              semanticHint: l10n.timelineOpenAnswersHint,
              child: entry,
            ),
    );
  }
}

/// "Hilal ekledi · ⌖ Kaş": the place gets the map-pin glyph, so it reads
/// as a location at a glance instead of a second name.
class _MemoryMeta extends StatelessWidget {
  const _MemoryMeta({required this.author, this.location});

  final String author;
  final String? location;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = context.type.caption.copyWith(color: colors.textTertiary);
    final place = location;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: author),
          if (place != null) ...[
            const TextSpan(text: '  ·  '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AtchaSpace.xs),
                child: Icon(
                  AtchaIcons.location,
                  size: AtchaIcons.scaled(context, AtchaSpace.md),
                  color: colors.textTertiary,
                ),
              ),
            ),
            TextSpan(text: place),
          ],
        ],
      ),
    );
  }
}
