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
import '../../onboarding/presentation/widgets/flow_layout.dart';

/// The opening: four short story pages, each the pair in its own arch on the
/// felt wall, one serif line with its italic word, one quiet sentence; both
/// ways in always within reach (`onb-welcome` of the board).
///
///   1  a calm place for the two of you, one small question a day
///   2  answer on your own: it stays sealed
///   3  open them together
///   4  your story adds up
///
/// Swiping is optional: "Başlayalım" and "Zaten hesabım var" never move.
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
    for (final story in _stories(context.l10n)) {
      unawaited(precacheImage(AssetImage(story.love.asset), context));
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    await ref.read(onboardingStoreProvider).setConnectIntent(null);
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
    final at = context.at;
    final stories = _stories(l10n);
    // Read outside the SafeArea, which takes the insets away from its child.
    final insets = MediaQuery.paddingOf(context);
    final bottomInset = insets.bottom;

    final rise = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.25, 1, curve: AtchaMotion.emphasized),
    );
    final actions = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.5, 1, curve: AtchaMotion.emphasized),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: WelcomeScreen.maxWidth),
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: WelcomeScreen.pageCount,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, i) => _StoryPage(
                      index: i,
                      story: stories[i],
                      topInset: insets.top,
                      pages: _pages,
                      entrance: i == 0 ? rise : null,
                    ),
                  ),
                ),
                FadeUp(
                  animation: actions,
                  distance: context.motion.fadeUpDistance,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      math.max(0, 36 - bottomInset),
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
                              height: 36,
                              child: Center(
                                child: SmoothPageIndicator(
                                  controller: _pages,
                                  count: WelcomeScreen.pageCount,
                                  onDotClicked: _goTo,
                                  effect: ExpandingDotsEffect(
                                    dotHeight: 6,
                                    dotWidth: 6,
                                    expansionFactor: 4,
                                    activeDotColor: at.ivory,
                                    dotColor: at.ivory.withValues(alpha: .26),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        FlowButton(
                          kind: AtButtonKind.canvas,
                          label: l10n.welcomeAtStart,
                          onPressed: _start,
                        ),
                        // The link's target is 48 high; the board sets its
                        // 20 px of text 14 px under the button.
                        AtLink(l10n.welcomeAtHaveAccount, onPressed: _start),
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

/// One story page: the pair's scene, the line, the sentence.
typedef _Story = ({AtchaLove love, String title, String body});

List<_Story> _stories(AppLocalizations l10n) => [
  (
    love: AtchaLove.embrace,
    title: l10n.welcomeAtTitle1,
    body: l10n.welcomeAtBody1,
  ),
  (
    love: AtchaLove.think,
    title: l10n.welcomeAtTitle2,
    body: l10n.welcomeAtBody2,
  ),
  (
    love: AtchaLove.cheers,
    title: l10n.welcomeAtTitle3,
    body: l10n.welcomeAtBody3,
  ),
  (
    love: AtchaLove.album,
    title: l10n.welcomeAtTitle4,
    body: l10n.welcomeAtBody4,
  ),
];

/// One story in the board's arrangement: the arch stage (330 x 302 on the
/// board), the headline 28 under it (46 / 50 serif), the line 14 under that.
/// While the page moves, the scene drifts a little slower than the words
/// (parallax) and both fade, so a swipe turns a page instead of sliding a
/// panel.
class _StoryPage extends StatelessWidget {
  const _StoryPage({
    required this.index,
    required this.story,
    required this.topInset,
    required this.pages,
    this.entrance,
  });

  final int index;
  final _Story story;

  /// The status bar's height, which the page sits under.
  final double topInset;
  final PageController pages;

  /// The first page also plays the opening entrance.
  final Animation<double>? entrance;

  /// The board's stage: 330 high, 20 px in from the gutter on each side.
  static const double stageHeight = 330;
  static const double minStageHeight = 150;

  /// Where the stage's top sits on the board, from the screen's top.
  static const double boardStageTop = 98;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final reduced = context.motion.reduced;
    final inset = topInset;
    final scaler = MediaQuery.textScalerOf(context);
    final headStyle = AtType.display.copyWith(
      fontSize: 46,
      height: 50 / 46,
      color: at.ivory,
    );
    final bodyStyle = AtType.small.copyWith(color: at.ivory2);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final textWidth = math.min(280.0, width - 48);
        final headScaler = AtchaType.wordSafeDisplayScaler(
          context,
          text: atPlain(story.title),
          style: headStyle,
          maxWidth: width - 48,
        );
        final headPainter = TextPainter(
          text: atRich(story.title, headStyle),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          textScaler: headScaler,
        )..layout(maxWidth: width - 48);
        final bodyPainter = TextPainter(
          text: TextSpan(text: story.body, style: bodyStyle),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout(maxWidth: textWidth);
        final headHeight = headPainter.height;
        final bodyHeight = bodyPainter.height;
        headPainter.dispose();
        bodyPainter.dispose();

        // The stage starts where the board's does (98 from the top) on a
        // tall screen, and closer to the top on a short one.
        final topGap = math.max(12.0, boardStageTop - inset);
        final stageH =
            (constraints.maxHeight -
                    topGap -
                    28 -
                    headHeight -
                    14 -
                    bodyHeight -
                    8)
                .clamp(minStageHeight, stageHeight);
        // The board's arch is 302 wide on 330: it keeps its proportion when
        // large text takes its height.
        final stageW = math.min(math.min(width - 88, 330.0), stageH * 0.915);

        final art = SizedBox(
          width: stageW,
          height: stageH,
          child: AtStage(
            arch: true,
            wall: at.felt,
            floor: at.sun ? const Color(0x1F3A0F22) : const Color(0x38000000),
            // The board's figure is 290 high on a 330 stage, 5 % off the
            // floor; the shipped cut-outs keep 18 px of air around it.
            sceneHeightFactor: 0.918,
            sceneBottomFactor: 0.035,
            scene: LayoutBuilder(
              builder: (context, c) =>
                  LoveFigure(story.love, height: c.maxHeight, settle: false),
            ),
          ),
        );

        final words = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              label: atPlain(story.title).replaceAll('\n', ' '),
              excludeSemantics: true,
              child: Text.rich(
                atRich(story.title, headStyle),
                textAlign: TextAlign.center,
                textScaler: headScaler,
              ),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: textWidth),
              child: Text(
                story.body,
                textAlign: TextAlign.center,
                style: bodyStyle,
              ),
            ),
          ],
        );

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                SizedBox(height: topGap),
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
                const SizedBox(height: 28),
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
