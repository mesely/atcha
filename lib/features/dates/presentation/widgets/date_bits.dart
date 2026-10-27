import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../play/presentation/hub/paper_bits.dart' show DashedRuleBelow;

/// A row of a paper (the board's `neden` row): a felt tile with a thread-line
/// icon, a title in the sans and a quiet line under it, and the board's
/// dashed rule below unless it is the [last] one.
class DatePaperRow extends StatelessWidget {
  const DatePaperRow({
    super.key,
    required this.hue,
    required this.icon,
    required this.title,
    this.sub,
    this.last = false,
    this.quiet = false,
  });

  final AtHue hue;

  /// An [AtIcons] name.
  final String icon;
  final String title;
  final String? sub;
  final bool last;

  /// The title in the second ink: a line that is only there to inform.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          AtTile(hue: hue, icon: icon, size: 40, radius: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AtType.rowTitle.copyWith(
                    fontSize: 14,
                    color: quiet ? at.ink2 : at.ink,
                  ),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub!,
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (last) return row;
    return DashedRuleBelow(color: at.ink.withValues(alpha: .14), child: row);
  }
}

/// A small caps label above a field of a paper sheet (its own heading for
/// screen readers).
class PaperLabel extends StatelessWidget {
  const PaperLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: AtEyebrow(text, onPaper: true));
}

/// A quiet note when there is nothing to show: a paper-cut object, a line in
/// the serif, a sentence and, when there is a way on, one small button.
class DateEmptyNote extends StatelessWidget {
  const DateEmptyNote({
    super.key,
    required this.object,
    required this.hue,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final String object;
  final AtHue hue;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      flat: true,
      radius: 22,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: AtObject(object, hue, size: 60)),
            const SizedBox(height: 18),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AtType.lead.copyWith(color: at.ivory),
                textScaler: AtchaType.displayScaler(context),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(color: at.ivory2),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              AtButton(
                label: actionLabel!,
                kind: AtButtonKind.canvas,
                small: true,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A line of a paper sheet that is switched on or off: its words on the left
/// and the board's switch (drawn for paper) on the right. The whole row is
/// the target.
class PaperSwitchRow extends StatelessWidget {
  const PaperSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.hue = AtHue.cini,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      semanticLabel: [title, ?subtitle].join('. '),
      toggled: value,
      excludeChildSemantics: true,
      selectionHaptic: true,
      borderRadius: BorderRadius.circular(14),
      scaleOnPress: false,
      builder: (context, state) => Opacity(
        opacity: onChanged == null ? .5 : 1,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AtType.rowTitle.copyWith(color: at.ink)),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: AtType.cap.copyWith(color: at.ink2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            AnimatedContainer(
              duration: motion.fast,
              curve: motion.curve,
              width: 50,
              height: 30,
              padding: const EdgeInsets.all(3),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value ? at.hue(hue).ink : at.ink.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(15),
                border: value
                    ? null
                    : Border.all(
                        color: at.ink.withValues(alpha: .26),
                        width: 1.2,
                      ),
              ),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: value ? at.paper : at.ink2,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4D14020A),
                      offset: Offset(0, 1.5),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A line of a problem on paper: the icon and the words, never colour alone.
class PaperProblem extends StatelessWidget {
  const PaperProblem(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: AtIcon(AtIcons.info, size: 16, color: AtField.errorOnPaper),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: AtType.small.copyWith(color: AtField.errorOnPaper),
          ),
        ),
      ],
    ),
  );
}
