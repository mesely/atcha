import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';

/// The app shell's frame around a tab: the body runs under the nav shelf,
/// whose geometry is the board's (`extendBody`), so what a tab draws is what
/// the phone shows.
class TabFrame extends StatelessWidget {
  const TabFrame({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: AtchaNavBar(
        currentIndex: index,
        onSelected: (_) {},
        destinations: [
          AtchaNavDestination(
            icon: AtchaIcons.today,
            label: l10n.navToday,
            iconName: AtIcons.today,
            atHue: AtHue.saffron,
            blob: 'a',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.explore,
            label: l10n.navExplore,
            hue: AtchaHue.play,
            iconName: AtIcons.explore,
            atHue: AtHue.cini,
            blob: 'b',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.discuss,
            label: l10n.navDiscuss,
            hue: AtchaHue.talk,
            iconName: AtIcons.talk,
            atHue: AtHue.rose,
            blob: 'c',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.timeline,
            label: l10n.navTimeline,
            hue: AtchaHue.memories,
            iconName: AtIcons.history,
            atHue: AtHue.kraft,
            blob: 'd',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.us,
            label: l10n.navUs,
            hue: AtchaHue.shared,
            iconName: AtIcons.us,
            atHue: AtHue.nar,
            blob: 'lens',
          ),
        ],
      ),
    );
  }
}
