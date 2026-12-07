import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../play/presentation/hub/atolye_looks.dart';
import '../../../play/presentation/hub/hub_sections.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import 'date_ideas_controller.dart';

/// The short line under an idea: how long it takes (or where, when the
/// catalogue does not say how long), what it costs and, on the big cards,
/// where. "45 dk · Ücretsiz".
String ideaMetaLine(BuildContext context, DateIdea idea, {bool place = false}) {
  final l10n = context.l10n;
  final when = ideaWhen(context, idea);
  final where = ideaPlace(idea);
  final whereText = where == null ? null : ideaTagLabel(l10n, where);
  return [
    if (when.isNotEmpty) when,
    ideaBudgetLabel(l10n, idea),
    if (place && whereText != null && whereText != when) whereText,
  ].join(' · ');
}

const _plateShadow = [
  BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
  BoxShadow(
    color: Color(0x990A0005),
    offset: Offset(0, 12),
    blurRadius: 16,
    spreadRadius: -10,
  ),
];

/// The plate of a date idea (the board's `kesfet-dates` plate): a big
/// paper-cut object on a tint of its hue. [children] are laid on it
/// (positioned: the save button).
class IdeaPlate extends StatelessWidget {
  const IdeaPlate({
    super.key,
    required this.idea,
    this.height = 130,
    this.objectSize = 84,
    this.radius = 22,
    this.children = const [],
  });

  final DateIdea idea;
  final double height;
  final double objectSize;
  final double radius;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final (object, hue) = ideaLook(idea.id, idea.art);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.at.hue(hue).paper,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: _plateShadow,
          ),
          child: ExcludeSemantics(
            child: AtObject(object, hue, size: objectSize),
          ),
        ),
        ...children,
      ],
    );
  }
}

/// The bookmark on an idea's plate: a disc that fills with ink when the idea
/// is kept. 48 pt to touch, 34 to see.
class IdeaSaveButton extends StatelessWidget {
  const IdeaSaveButton({
    super.key,
    required this.saved,
    required this.title,
    required this.onPressed,
  });

  final bool saved;
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: saved
          ? l10n.ideasUnsaveSemantics(title)
          : l10n.ideasSaveSemantics(title),
      toggled: saved,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(24),
      haptic: AtchaHaptic.selection,
      builder: (context, state) => SizedBox.square(
        dimension: 48,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: saved ? at.ink : at.paper.withValues(alpha: .78),
              border: Border.all(
                color: saved ? at.ink : at.ink.withValues(alpha: .24),
                width: 1.2,
              ),
            ),
            child: AnimatedSwitcher(
              duration: context.motion.base,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: context.reduceMotion
                      ? Curves.linear
                      : Curves.elasticOut,
                ),
                child: child,
              ),
              child: Center(
                key: ValueKey(saved),
                child: AtIcon(
                  AtIcons.bookmark,
                  size: 18,
                  color: saved ? const Color(0xFFFFEFE4) : at.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An idea as a plate: its object on a tint of its hue, the title in the
/// serif and one quiet line underneath; the bookmark sits on the plate.
class IdeaTile extends StatelessWidget {
  const IdeaTile({
    super.key,
    required this.idea,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
    this.panelHeight = 130,
  });

  final DateIdea idea;
  final bool saved;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final title = localized(context, idea.title);
    final meta = ideaMetaLine(context, idea);
    // The save button is a sibling of the card, not inside it: a card that
    // hides its children from a screen reader would hide the button too.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: [title, meta].join(', '),
          excludeChildSemantics: true,
          borderRadius: BorderRadius.circular(22),
          pressScale: context.motion.pressScaleSubtle,
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              IdeaPlate(idea: idea, height: panelHeight),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.lead.copyWith(
                    fontSize: 18,
                    height: 22 / 18,
                    color: at.ivory,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 3, 2, 0),
                child: Text(meta, style: AtType.cap.copyWith(color: at.ivory3)),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IdeaSaveButton(
            saved: saved,
            title: title,
            onPressed: onToggle,
          ),
        ),
      ],
    );
  }
}

/// The featured idea: its plate across the page, then the idea in words.
class IdeaFeatureCard extends StatelessWidget {
  const IdeaFeatureCard({
    super.key,
    required this.idea,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
  });

  final DateIdea idea;
  final bool saved;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final title = localized(context, idea.title);
    final (_, hue) = ideaLook(idea.id, idea.art);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: '${l10n.ideasFeaturedEyebrow}. $title',
          excludeChildSemantics: true,
          borderRadius: BorderRadius.circular(22),
          pressScale: context.motion.pressScaleSubtle,
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IdeaPlate(idea: idea, height: 176, objectSize: 116),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AtEyebrow(
                      l10n.ideasFeaturedEyebrow,
                      color: at.hue(hue).deep,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: AtType.h3.copyWith(color: at.ivory),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localized(context, idea.body),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.small.copyWith(color: at.ivory2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ideaMetaLine(context, idea, place: true),
                      style: AtType.cap.copyWith(color: at.ivory3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: IdeaSaveButton(
            saved: saved,
            title: title,
            onPressed: onToggle,
          ),
        ),
      ],
    );
  }
}
