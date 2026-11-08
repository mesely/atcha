import 'package:flutter/widgets.dart';

import '../design/art/love.dart';
import '../design/design.dart';

/// The tab pages as an indexed stack that keeps every tab alive (state,
/// scroll position) and lets the tab you switch to **arrive**: a fade and a
/// small rise of 8 pt (`AtchaMotion.durationStandard`, `curveShared`). Nothing
/// moves under reduced motion. See `docs/design/ATCHA_MOTION.md`.
class TabStack extends StatefulWidget {
  const TabStack({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<TabStack> createState() => _TabStackState();
}

class _TabStackState extends State<TabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  /// The decorations come back different: every time the app is opened again.
  late final AppLifecycleListener _lifecycle;

  @override
  void didUpdateWidget(TabStack old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    // ...and every time you move to another tab.
    loveReroll();
    final motion = AtchaMotion.of(context);
    if (motion.reduced) {
      _controller.value = 1;
      return;
    }
    _controller.duration = motion.durationStandard;
    _controller.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: loveReroll);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = AtchaMotion.of(context);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: motion.curveShared,
    );
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1).animate(curved),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.01),
          end: Offset.zero,
        ).animate(curved),
        child: IndexedStack(index: widget.index, children: widget.children),
      ),
    );
  }
}
