import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import 'session_faces.dart';

/// One of the two answers, quoted: the face, the name, the words. Today's
/// opened question and Geçmiş's echo draw it on paper.
class SaidLine extends StatelessWidget {
  const SaidLine({
    super.key,
    required this.name,
    required this.text,
    this.partner = false,
  });

  final String name;
  final String text;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      container: true,
      label: '$name: $text',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SessionFace(partner: partner, onPaper: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AtType.cap.copyWith(
                    color: at.ink.withValues(alpha: .74),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: AtType.body.copyWith(color: at.ink, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
