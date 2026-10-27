import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design/art/atcha_grain.dart';
import '../../../../design/art/love.dart';
import '../../../../design/design.dart';
import '../../domain/review_items.dart';
import 'bab_frame.dart';

/// "Neden bunu soruyoruz?": what a question is about and an honest line on
/// how much is known. With no [item], how the whole review works. A sheet of
/// paper rising over the canvas, as the board draws "Neden bu?".
Future<void> showReviewWhy(BuildContext context, {ReviewItem? item}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.colors.scrim,
      elevation: 0,
      builder: (context) => _WhySheet(item: item),
    );

class _WhySheet extends StatelessWidget {
  const _WhySheet({this.item});

  final ReviewItem? item;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: l10n.monthlyWhyTitle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: at.paper,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              offset: Offset(0, -20),
              blurRadius: 40,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: Stack(
            children: [
              const Positioned.fill(child: AtchaGrain(opacity: 0.07)),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: at.ink3.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AtEyebrow(
                                item?.construct.label ?? l10n.monthlyIntroWhy,
                                onPaper: true,
                              ),
                              const SizedBox(height: 6),
                              Semantics(
                                header: true,
                                child: Text.rich(
                                  atRich(
                                    l10n.monthlyWhySheetTitle,
                                    AtType.h3.copyWith(
                                      color: at.ink,
                                      fontSize: 28,
                                      height: 33 / 28,
                                    ),
                                  ),
                                  textScaler: AtchaType.displayScaler(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        const BabScene(AtchaLove.point, height: 96),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item?.construct.why ?? l10n.monthlyWhyIntro,
                      style: AtType.small.copyWith(color: at.ink2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.monthlyWhyHonest,
                      style: AtType.cap.copyWith(color: at.ink3),
                    ),
                    const SizedBox(height: 24),
                    AtButton(
                      key: const ValueKey('monthly-why-close'),
                      label: l10n.monthlyWhyClose,
                      onPressed: () =>
                          unawaited(Navigator.of(context).maybePop()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
