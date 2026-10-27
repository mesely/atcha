import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design/art/love.dart';
import '../../design/design.dart';
import '../monthly_review/domain/review_models.dart';
import '../monthly_review/presentation/monthly_review_providers.dart';
import '../monthly_review/presentation/widgets/bab_frame.dart';
import '../monthly_review/presentation/widgets/postcard.dart';
import '../session/presentation/avatar_providers.dart';
import '../us/presentation/us_providers.dart';
import 'year_screen.dart' show yearCards;

/// The year's book, page by page: a cover, then the postcards you collected,
/// one to a page, in the order of the months. A preview of what the
/// postcards add up to; it stays in the app, only the two of you can open
/// it, and nothing here prints, exports or promises a copy.
class YearbookPreviewScreen extends ConsumerStatefulWidget {
  const YearbookPreviewScreen({super.key, this.year});

  /// The year of the book; this year when null.
  final int? year;

  @override
  ConsumerState<YearbookPreviewScreen> createState() =>
      _YearbookPreviewScreenState();
}

class _YearbookPreviewScreenState extends ConsumerState<YearbookPreviewScreen> {
  final _controller = PageController(viewportFraction: 0.88);
  var _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final today = ref.watch(usTodayProvider);
    final year = widget.year ?? today.year;
    final all = ref.watch(monthlyCardsProvider).value ?? const <MonthlyCard>[];
    final cards = yearCards(all, year);
    final total = cards.length + 1;
    final size = MediaQuery.sizeOf(context);
    final pageHeight = (size.height - 330).clamp(380.0, 640.0);
    final cardWidth = (size.width * 0.88 - 24).clamp(240.0, 330.0);
    final left = ref.watch(myAvatarImageProvider);
    final right = ref.watch(partnerAvatarImageProvider);
    return BabFrame(
      title: l10n.yearBookPreviewEyebrow,
      onExit: () => context.pop(),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: l10n.yearBookPage(_page + 1, total),
            liveRegion: true,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < total; i++)
                    AnimatedContainer(
                      duration: context.motion.fast,
                      width: i == _page ? 18 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: i == _page
                            ? at.hue(AtHue.nar).ink
                            : at.ivory.withValues(alpha: 0.2),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.yearBookPreviewNote,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory2),
          ),
        ],
      ),
      children: [
        SizedBox(
          height: pageHeight,
          child: PageView.builder(
            key: const ValueKey('year-book-pages'),
            controller: _controller,
            itemCount: total,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.fromLTRB(8, 26, 8, 10),
              child: i == 0
                  ? _Cover(year: year)
                  : Center(
                      child: SingleChildScrollView(
                        clipBehavior: Clip.none,
                        child: Postcard(
                          card: cards[i - 1],
                          width: cardWidth,
                          tilt: i.isEven ? 1.2 : -1.2,
                          leftImage: left,
                          rightImage: right,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The cover: the pair, the year and the book's title.
class _Cover extends StatelessWidget {
  const _Cover({required this.year});

  final int year;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return LayoutBuilder(
      // The centred tape needs the paper's width.
      builder: (context, box) => AtPaper(
        width: box.maxWidth,
        padding: const EdgeInsets.all(24),
        tapes: const [AtTapeSpec.centre(AtHue.kraft)],
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BabScene(AtchaLove.heart, height: 150),
              const SizedBox(height: 18),
              Text('$year', style: AtType.eyebrow.copyWith(color: at.ink2)),
              const SizedBox(height: 6),
              Text.rich(
                atRich(l10n.yearBookTitle, AtType.h2.copyWith(color: at.ink)),
                textAlign: TextAlign.center,
                textScaler: AtchaType.displayScaler(context),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.yearBookLead,
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(color: at.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
