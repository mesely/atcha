import 'package:flutter/widgets.dart';

/// Dragging any vertical list closes the keyboard, as in a messages app. A
/// text field that scrolls its own lines keeps it, and so does a scroll the
/// code starts (a jump to the newest message).
class KeyboardDismissOnDrag extends StatelessWidget {
  const KeyboardDismissOnDrag({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollStartNotification>(
        onNotification: (n) {
          if (n.dragDetails != null &&
              n.metrics.axis == Axis.vertical &&
              n.context?.findAncestorWidgetOfExactType<EditableText>() ==
                  null) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
          return false;
        },
        child: child,
      );
}
