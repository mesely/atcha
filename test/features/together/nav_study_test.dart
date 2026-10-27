@Tags(['golden'])
library;

import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// The navigation capsule over content that scrolls beneath it, in both
/// worlds (the glass has something to blur).
void main() {
  installTolerantGoldenComparator();
  for (final variant in AtchaThemeVariant.values) {
    for (final index in [0, 2]) {
      testWidgets('nav ${variant.name} tab $index', (tester) async {
        await pumpScreen(
          tester,
          Builder(
            builder: (context) => Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: ListView(
                padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
                children: [
                  for (var i = 0; i < 9; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: i.isEven
                          ? PaperCard(
                              child: Text(
                                'Bir yaz akşamı, pencereden giren ışık',
                                style: context.type.title3.copyWith(
                                  color: context.colors.onPaper,
                                ),
                              ),
                            )
                          : AtchaCard(
                              child: Text(
                                'Konuştuklarımız',
                                style: context.type.headline,
                              ),
                            ),
                    ),
                ],
              ),
              bottomNavigationBar: AtchaNavBar(
                currentIndex: index,
                onSelected: (_) {},
                destinations: [
                  AtchaNavDestination(
                    icon: AtchaIcons.today,
                    label: context.l10n.navToday,
                    iconName: AtIcons.today,
                    atHue: AtHue.saffron,
                    blob: 'a',
                  ),
                  AtchaNavDestination(
                    icon: AtchaIcons.explore,
                    label: context.l10n.navExplore,
                    iconName: AtIcons.explore,
                    atHue: AtHue.cini,
                    blob: 'b',
                  ),
                  AtchaNavDestination(
                    icon: AtchaIcons.talk,
                    label: context.l10n.navDiscuss,
                    iconName: AtIcons.talk,
                    atHue: AtHue.rose,
                    blob: 'c',
                  ),
                  AtchaNavDestination(
                    icon: AtchaIcons.timeline,
                    label: context.l10n.navTimeline,
                    iconName: AtIcons.history,
                    atHue: AtHue.kraft,
                    blob: 'd',
                  ),
                  AtchaNavDestination(
                    icon: AtchaIcons.us,
                    label: context.l10n.navUs,
                    iconName: AtIcons.us,
                    atHue: AtHue.nar,
                    blob: 'lens',
                  ),
                ],
              ),
            ),
          ),
          variant: variant,
          forGolden: true,
        );
        await boardShot(tester, 'nav-${variant.name}-$index');
        await expectLater(
          find.byType(WidgetsApp).first,
          matchesGoldenFile('goldens/nav_${variant.name}_$index.png'),
        );
        debugDisableShadows = true;
      });
    }
  }
}
