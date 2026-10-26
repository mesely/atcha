import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../couple/presentation/widgets/fade_up.dart';
import '../../onboarding/data/onboarding_draft.dart';

/// The opening: four short story pages, each an original two-circle scene
/// and one serif line, with both ways in always within reach.
///
///   1  one question a day, just for the two of you
///   2  answer on your own: it stays sealed
///   3  open them together
///   4  your story grows
///
/// Swiping is optional: "Başla" and "Davet kodum var" never move.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  /// Length of the opening entrance.
  static const sequence = Duration(milliseconds: 1100);

  static const pageCount = 4;

  /// The column on wide screens: a story, not a dashboard.
  static const maxWidth = 460.0;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: WelcomeScreen.sequence,
  );
  final _pages = PageController();
  int _page = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduced) {
      _entrance.value = 1;
    } else if (_entrance.isDismissed) {
      _entrance.forward();
    }
    for (final scene in AtchaIllustration.onboarding) {
      AtchaScene.precache(scene);
    }
    // The bespoke story art, once built: decoded before the first swipe.
    unawaited(
      precacheAtchaArtwork(context, [
        for (final s in _stories(context.l10n)) s.artwork,
      ], logicalWidth: _StoryPage.maxArtWidth),
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _start({required bool haveCode}) async {
    await ref
        .read(onboardingStoreProvider)
        .setConnectIntent(haveCode ? ConnectMode.enter : null);
    if (mounted) await context.push(Routes.auth);
  }

  void _goTo(int page) {
    unawaited(AtchaHaptics.selection());
    final motion = context.motion;
    if (motion.reduced) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page, duration: motion.slow, curve: motion.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final stories = _stories(l10n);

    final rise = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.25, 1, curve: AtchaMotion.emphasized),
    );
    final actions = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.5, 1, curve: AtchaMotion.emphasized),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: WelcomeScreen.maxWidth),
            child: Column(
              children: [
                const SizedBox(height: AtchaSpace.md),
                FadeUp(
                  animation: actions,
                  distance: 0,
                  child: const _Wordmark(),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: WelcomeScreen.pageCount,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, i) => _StoryPage(
                      index: i,
                      story: stories[i],
                      pages: _pages,
                      entrance: i == 0 ? rise : null,
                    ),
                  ),
                ),
                FadeUp(
                  animation: actions,
                  distance: context.motion.fadeUpDistance,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AtchaSpace.gutter,
                      AtchaSpace.sm,
                      AtchaSpace.gutter,
                      AtchaSpace.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Semantics(
                            label: l10n.welcomePage(
                              _page + 1,
                              WelcomeScreen.pageCount,
                            ),
                            excludeSemantics: true,
                            child: SizedBox(
                              height: AtchaSpace.x2l,
                              child: Center(
                                child: SmoothPageIndicator(
                                  controller: _pages,
                                  count: WelcomeScreen.pageCount,
                                  onDotClicked: _goTo,
                                  effect: ExpandingDotsEffect(
                                    dotHeight: AtchaSpace.sm - 2,
                                    dotWidth: AtchaSpace.sm - 2,
                                    expansionFactor: 4,
                                    activeDotColor: colors.textPrimary,
                                    dotColor: colors.textPrimary.withValues(
                                      alpha: 0.24,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.lg),
                        AtchaButton.primary(
                          label: l10n.welcomeStart,
                          trailingIcon: AtchaIcons.forward,
                          haptic: AtchaHaptic.light,
                          onPressed: () => _start(haveCode: false),
                        ),
                        const SizedBox(height: AtchaSpace.xs),
                        AtchaButton.tertiary(
                          label: l10n.welcomeHaveCode,
                          icon: AtchaIcons.link,
                          expand: true,
                          onPressed: () => _start(haveCode: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A story page: its bespoke art ([artwork]) and the original scene that
/// stands in until that art is built.
typedef _Story = ({
  AtchaArtwork artwork,
  AtchaIllustration scene,
  String title,
  String body,
});

List<_Story> _stories(AppLocalizations l10n) => [
  (
    artwork: AtchaArtwork.welcome,
    scene: AtchaIllustration.onboardingDaily,
    title: l10n.welcomeTitle,
    body: l10n.welcomeStoryBody1,
  ),
  (
    artwork: AtchaArtwork.answerSeparately,
    scene: AtchaIllustration.onboardingSealed,
    title: l10n.welcomeStoryTitle2,
    body: l10n.welcomeStoryBody2,
  ),
  (
    artwork: AtchaArtwork.reveal,
    scene: AtchaIllustration.onboardingReveal,
    title: l10n.welcomeStoryTitle3,
    body: l10n.welcomeStoryBody3,
  ),
  (
    artwork: AtchaArtwork.sharedHistory,
    scene: AtchaIllustration.onboardingStory,
    title: l10n.welcomeStoryTitle4,
    body: l10n.welcomeStoryBody4,
  ),
];

/// The brand mark and the name, small and quiet, at the top.
class _Wordmark extends StatelessWidget {
  const _Wordmark();

  static const markWidth = 30.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      header: true,
      label: context.l10n.appName,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AtchaScene(
            context.colors.isLight
                ? AtchaIllustration.markWine
                : AtchaIllustration.markIvory,
            width: markWidth,
          ),
          const SizedBox(width: AtchaSpace.sm),
          Text(
            context.l10n.appName,
            style: context.type.overline.copyWith(
              color: colors.textPrimary,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }
}

/// One story: the scene, the line, the sentence. While the page moves, the
/// scene drifts a little slower than the words (parallax) and both fade, so
/// a swipe feels like turning a page rather than sliding a panel.
class _StoryPage extends StatelessWidget {
  const _StoryPage({
    required this.index,
    required this.story,
    required this.pages,
    this.entrance,
  });

  final int index;
  final _Story story;
  final PageController pages;

  /// The first page also plays the opening entrance.
  final Animation<double>? entrance;

  /// Scene on its own canvas (360×320); never wider than this.
  static const maxArtWidth = 360.0;

  /// Space the words need under the scene before it starts to shrink.
  static const textReserve = 216.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final reduced = context.motion.reduced;
    final compact = MediaQuery.sizeOf(context).height < 720;

    return LayoutBuilder(
      builder: (context, constraints) {
        final variant = colors.variant;
        final bespoke = story.artwork.isBuilt(variant);
        final ratio = bespoke
            ? story.artwork.aspectFor(variant)
            : story.scene.aspectRatio;
        final artWidth = math.max(
          0.0,
          math.min(
            math.min(constraints.maxWidth, maxArtWidth),
            // Larger text needs more room for the words: the scene gives
            // way first, so the lines never slide under the page dots.
            (constraints.maxHeight -
                    textReserve *
                        MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 2.2)
                            .scale(1)) *
                ratio,
          ),
        );

        final scene = AtchaScene(story.scene, width: artWidth);
        // The first page is the pair: Atcha's face, from the first second.
        final art = index == 0
            ? LoveFigure(
                AtchaLove.embrace,
                height: artWidth * 0.95,
                settle: false,
              )
            : bespoke
            ? AtchaArt(story.artwork, width: artWidth, fallback: scene)
            : scene;
        final words = Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
          child: Column(
            children: [
              Semantics(
                header: true,
                child: Text(
                  story.title,
                  textAlign: TextAlign.center,
                  textScaler: AtchaType.displayScaler(context),
                  style: (compact ? type.momentSmall : type.moment).copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                story.body,
                textAlign: TextAlign.center,
                style: type.body.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        );

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Parallax(
                  pages: pages,
                  index: index,
                  depth: reduced ? 0 : 0.35,
                  child: entrance == null
                      ? art
                      : AnimatedBuilder(
                          animation: entrance!,
                          builder: (context, child) => Opacity(
                            opacity: entrance!.value,
                            child: Transform.scale(
                              scale: 0.94 + 0.06 * entrance!.value,
                              child: child,
                            ),
                          ),
                          child: art,
                        ),
                ),
                SizedBox(height: compact ? AtchaSpace.md : AtchaSpace.xl),
                _Parallax(
                  pages: pages,
                  index: index,
                  depth: 0,
                  child: entrance == null
                      ? words
                      : FadeUp(
                          animation: entrance!,
                          distance: context.motion.entranceDistance,
                          child: words,
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Offsets [child] against the page scroll by [depth] of the page width
/// and fades it as it leaves.
class _Parallax extends StatelessWidget {
  const _Parallax({
    required this.pages,
    required this.index,
    required this.depth,
    required this.child,
  });

  final PageController pages;
  final int index;
  final double depth;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: pages,
    builder: (context, child) {
      final page = pages.hasClients && pages.position.haveDimensions
          ? pages.page ?? pages.initialPage.toDouble()
          : pages.initialPage.toDouble();
      final delta = (index - page).clamp(-1.0, 1.0);
      final width = MediaQuery.sizeOf(context).width;
      return Opacity(
        opacity: (1 - delta.abs() * 0.8).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(-delta * width * depth, 0),
          child: child,
        ),
      );
    },
    child: child,
  );
}
