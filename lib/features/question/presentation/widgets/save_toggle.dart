import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import 'answer_frame.dart';

/// The bookmark that keeps a revealed answer in your shared history. The
/// confirmation is in place: the round button fills with its hue.
class SaveToggle extends StatelessWidget {
  const SaveToggle({
    super.key,
    required this.saved,
    required this.onPressed,
    this.compact = false,
  });

  final bool saved;
  final VoidCallback onPressed;

  /// The round top-bar button; otherwise a pill with the word beside it.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = saved ? l10n.revealSaved : l10n.revealSave;
    if (compact) {
      return AnswerBarButton(
        AtIcons.bookmark,
        onPressed: onPressed,
        semanticLabel: label,
        active: saved,
      );
    }
    return AtButton(
      label: label,
      icon: AtIcons.bookmark,
      kind: saved ? AtButtonKind.hue : AtButtonKind.ghost,
      hue: AtHue.nar,
      small: true,
      expand: false,
      onPressed: onPressed,
    );
  }
}
