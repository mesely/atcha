import 'package:flutter/widgets.dart';

/// Fades [child] in while it rises [distance] dp, driven by [animation].
/// Pass `context.motion.fadeUpDistance` so reduced motion only fades.
class FadeUp extends StatelessWidget {
  const FadeUp({
    super.key,
    required this.animation,
    required this.distance,
    required this.child,
  });

  final Animation<double> animation;
  final double distance;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) => Opacity(
      opacity: animation.value.clamp(0, 1),
      child: Transform.translate(
        offset: Offset(0, (1 - animation.value) * distance),
        child: child,
      ),
    ),
    child: child,
  );
}
