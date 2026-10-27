import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// An [AtButton] that can be busy: while [busy] the label gives way to the
/// pair loader and the button does not take presses. (The board's button has
/// no loading state of its own.)
class BusyAtButton extends StatelessWidget {
  const BusyAtButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.kind = AtButtonKind.ink,
    this.icon,
    this.small = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final AtButtonKind kind;
  final String? icon;
  final bool small;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fg = switch (kind) {
      AtButtonKind.ink => const Color(0xFFFFEFE4),
      AtButtonKind.canvas => at.sun ? const Color(0xFFFFEFE4) : at.ink,
      AtButtonKind.hue => const Color(0xFF2B0B17),
      AtButtonKind.ghost => at.ivory,
    };
    return Stack(
      alignment: Alignment.center,
      children: [
        AtButton(
          label: busy ? '' : label,
          semanticLabel: label,
          kind: kind,
          icon: busy ? null : icon,
          small: small,
          expand: expand,
          onPressed: busy ? null : onPressed,
        ),
        if (busy) IgnorePointer(child: AtchaSpinner(size: 22, color: fg)),
      ],
    );
  }
}
