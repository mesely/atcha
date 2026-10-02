import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/art/art.dart';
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
    this.onOpenGuide,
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

  /// Opens a finished guide by its session (activity) id.
  final ValueChanged<String>? onOpenGuide;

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
        final GuideEntry e => _GuideContent(
          entry: e,
          onOpen: onOpenGuide == null ? null : () => onOpenGuide!(e.id),
        ),
        final AskEntry e => _AskContent(
          entry: e,
          partnerName: partnerName,
          onOpen: () => onOpenAnswers(e.id),
        ),
        final SavedEntry e => _SavedContent(
          entry: e,
          partnerName: partnerName,
          onOpen: () => onOpenAnswers(e.itemId),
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

/// A month opens with its name large and the year quiet beside it, then a
/// hairline running to the edge: a chapter break in the journal.
class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final locale = _locale(context);
    final title = monthTitle(locale, month);
    final name = DateFormat.MMMM(locale).format(month);
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.x3l),
      child: Semantics(
        header: true,
        label: title,
        excludeSemantics: true,
        child: Row(
          children: [
            Text(name, style: type.title3.copyWith(color: colors.textPrimary)),
            const SizedBox(width: AtchaSpace.sm),
            Text(
              '${month.year}',
              style: type.subhead.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Container(
                height: AtchaSpace.hairline,
                color: colors.borderSubtle,
              ),
            ),
          ],
        ),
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
    final content = _WithObject(
      object: AtchaObject.forGameType(entry.gameTypeId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow.parts(eyebrow),
          const SizedBox(height: AtchaSpace.sm),
          Text(title, style: type.headline.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.xs),
          Text(count, style: type.caption.copyWith(color: colors.textTertiary)),
        ],
      ),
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
    final content = _WithObject(
      object: AtchaObject.lightBulb,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(l10n.timelineIdea),
          const SizedBox(height: AtchaSpace.sm),
          Text(title, style: type.headline.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.xs),
          Text(by, style: type.caption.copyWith(color: colors.textTertiary)),
        ],
      ),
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

  /// Follows another milestone: the two sit closer together.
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
    final moment = MilestoneMoment(
      numeral: numeral,
      label: label,
      object: milestoneObject(milestone.kind),
      // A quoted milestone is dated by its quote; otherwise by itself.
      date: quote == null ? longDate(locale, milestone.date) : null,
      quote: quote,
      quoteAttribution: quote == null || quoteDay == null
          ? null
          : longDate(locale, quoteDay),
      accent: accent,
    );
    final itemId = milestone.itemId;
    return Padding(
      padding: EdgeInsets.only(
        top: sharesRule ? AtchaSpace.md : AtchaSpace.x2l,
      ),
      child: itemId == null
          ? Semantics(
              container: true,
              label: sentence,
              excludeSemantics: true,
              child: moment,
            )
          : _PressableEntry(
              onPressed: () => onOpenAnswers(itemId),
              semanticLabel: sentence,
              semanticHint: l10n.timelineOpenAnswersHint,
              child: moment,
            ),
    );
  }
}

/// The object a milestone carries.
AtchaObject milestoneObject(MilestoneKind kind) => switch (kind) {
  MilestoneKind.storyStart => AtchaObject.seedling,
  MilestoneKind.connected => AtchaObject.link,
  MilestoneKind.dayCount => AtchaObject.sparkles,
  MilestoneKind.anniversary => AtchaObject.clinkingGlasses,
  MilestoneKind.answersTogether => AtchaObject.glowingStar,
  MilestoneKind.firstAnswer => AtchaObject.speechBalloon,
  MilestoneKind.onThisDay => AtchaObject.hourglass,
};

/// A milestone as a full-width moment: glass with a soft glow (champagne
/// for the newest), the number large, its object at the side, and a quote
/// from that day when there is one.
class MilestoneMoment extends StatelessWidget {
  const MilestoneMoment({
    super.key,
    required this.numeral,
    required this.label,
    required this.object,
    this.date,
    this.quote,
    this.quoteAttribution,
    this.accent = false,
  });

  final String numeral;
  final String label;
  final AtchaObject object;
  final String? date;
  final String? quote;
  final String? quoteAttribution;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final glow = accent ? colors.champagne : colors.rose;
    return GlassSurface(
      tint: glow.withValues(alpha: accent ? 0.10 : 0.05),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      numeral,
                      style: type.numeral.copyWith(
                        color: accent ? colors.champagne : colors.textPrimary,
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                    const SizedBox(height: AtchaSpace.xs),
                    Eyebrow(label, color: colors.textSecondary),
                    if (date case final d?) ...[
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        d,
                        style: type.caption.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AtchaSpace.md),
              ArtObject(object, size: 72, glowColor: glow),
            ],
          ),
          if (quote case final q?) ...[
            const SizedBox(height: AtchaSpace.lg),
            Text(
              context.l10n.quoted(q),
              style: type.quote.copyWith(
                color: colors.textPrimary,
                fontStyle: FontStyle.italic,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
            if (quoteAttribution case final a?) ...[
              const SizedBox(height: AtchaSpace.sm),
              Text(a, style: type.caption.copyWith(color: colors.textTertiary)),
            ],
          ],
        ],
      ),
    );
  }
}

/// Text on the leading side, a 3D object on the trailing side.
class _WithObject extends StatelessWidget {
  const _WithObject({required this.object, required this.child});

  final AtchaObject object;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: child),
      const SizedBox(width: AtchaSpace.md),
      ArtObject(object, size: 56),
    ],
  );
}

class _GuideContent extends StatelessWidget {
  const _GuideContent({required this.entry, this.onOpen});

  final GuideEntry entry;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final title = entry.title.resolve(_language(context));
    final category = guideCategoryLabel(l10n, entry.category);
    final eyebrow = [l10n.timelineGuide, ?category];
    final count = l10n.timelineGuideAnswers(entry.total);
    final label = [
      longDate(_locale(context), entry.day),
      eyebrow.join(', '),
      title,
      count,
    ].join('. ');
    final content = _WithObject(
      object: entry.art != null
          ? AtchaObject.forArtKey(entry.art)
          : AtchaObject.forGuideCategory(entry.category),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow.parts(eyebrow),
          const SizedBox(height: AtchaSpace.sm),
          Text(title, style: type.headline.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.xs),
          Text(count, style: type.caption.copyWith(color: colors.textTertiary)),
        ],
      ),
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

/// A question one of you wrote: set in on a rose rule, the asker's voice.
class _AskContent extends StatelessWidget {
  const _AskContent({
    required this.entry,
    required this.onOpen,
    this.partnerName,
  });

  final AskEntry entry;
  final String? partnerName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final prompt = entry.prompt.resolve(_language(context));
    final by = entry.askedByMe
        ? l10n.timelineAskedByMe
        : l10n.timelineAskedByPartner(partnerName ?? l10n.partnerFallbackName);
    return _PressableEntry(
      onPressed: onOpen,
      semanticLabel: [
        longDate(_locale(context), entry.day),
        l10n.timelineAsk,
        prompt,
        by,
      ].join('. '),
      semanticHint: l10n.timelineOpenAnswersHint,
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: AtchaSpace.lg),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: colors.rose.withValues(alpha: 0.6),
              width: AtchaSpace.xxs,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(l10n.timelineAsk, color: colors.rose),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              prompt,
              style: type.quote.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: AtchaSpace.md),
            Text(by, style: type.caption.copyWith(color: colors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

/// A kept reveal: a small slip of paper in the journal.
class _SavedContent extends StatelessWidget {
  const _SavedContent({
    required this.entry,
    required this.onOpen,
    this.partnerName,
  });

  final SavedEntry entry;
  final String? partnerName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prompt = entry.prompt.resolve(_language(context));
    final by = entry.savedByMe
        ? l10n.timelineSavedByMe
        : l10n.timelineSavedByPartner(partnerName ?? l10n.partnerFallbackName);
    return PaperCard(
      onPressed: onOpen,
      semanticLabel: [
        longDate(_locale(context), entry.day),
        l10n.timelineSaved,
        prompt,
        by,
      ].join('. '),
      semanticHint: l10n.timelineOpenAnswersHint,
      shadow: false,
      tilt: -0.006,
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AtchaIcons.bookmarkFill,
                  size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                  color: context.colors.roseDeep,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(child: Eyebrow(l10n.timelineSaved)),
              ],
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.quoted(prompt),
              style: context.type.callout.copyWith(
                color: context.ink,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              by,
              style: context.type.caption.copyWith(color: context.inkTertiary),
            ),
          ],
        ),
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
