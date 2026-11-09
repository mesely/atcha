import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// How long a finger rests on a row before it lifts for reordering. The
/// platform's long press (500 ms) felt like a wait in the ranking games
/// (owner review, 1.2); 150 ms still lets a quick swipe scroll the page.
const quickDragDelay = Duration(milliseconds: 150);

/// [ReorderableDelayedDragStartListener] with a short delay: a row lifts
/// almost as soon as it is held.
class QuickDragStartListener extends ReorderableDragStartListener {
  const QuickDragStartListener({
    super.key,
    required super.child,
    required super.index,
    super.enabled,
  });

  @override
  MultiDragGestureRecognizer createRecognizer() =>
      DelayedMultiDragGestureRecognizer(
        delay: quickDragDelay,
        debugOwner: this,
      );
}
