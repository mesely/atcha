import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../question/presentation/widgets/session_faces.dart';
import '../../../session/presentation/session_controller.dart';
import '../../domain/review_reveal.dart';

/// One question of the month on a paper note, and what each of you answered
/// under it: your face and name, then theirs. Words, never a score.
class QuestionAnswers extends ConsumerWidget {
  const QuestionAnswers({
    super.key,
    required this.entry,
    this.eyebrow,
    this.tilt = 0,
    this.taped = false,
  });

  final RevealEntry entry;

  /// A word over the question (e.g. "Ayın sorusu"); none by default.
  final String? eyebrow;

  /// Degrees.
  final double tilt;

  /// A strip of tape on top (a note stuck under a postcard).
  final bool taped;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final session = ref.watch(sessionProvider).value;
    final me = session?.me.firstName.trim() ?? '';
    final them = session?.partner?.firstName.trim() ?? '';
    final item = entry.item;
    return AtPaper(
      key: ValueKey('qa-${item.key}'),
      tilt: tilt,
      stitched: false,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      tapes: taped ? const [AtTapeSpec(AtHue.kraft, left: 26, width: 64)] : [],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (eyebrow case final e?) ...[
            AtEyebrow(e, onPaper: true),
            const SizedBox(height: 6),
          ],
          Text(
            item.prompt,
            style: AtType.lead.copyWith(
              color: at.ink,
              fontSize: 18,
              height: 24 / 18,
            ),
          ),
          const SizedBox(height: 14),
          _Answer(
            face: const SessionFace(size: 32, onPaper: true),
            name: me.isEmpty ? l10n.monthlyYou : me,
            text: answerText(item, entry.mine),
          ),
          const SizedBox(height: 10),
          _Answer(
            face: const SessionFace(partner: true, size: 32, onPaper: true),
            name: them.isEmpty ? l10n.partnerFallbackName : them,
            text: answerText(item, entry.theirs),
          ),
        ],
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({required this.face, required this.name, required this.text});

  /// The face: the picture that person chose, else their initial.
  final Widget face;
  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      container: true,
      label: '$name: $text',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            face,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AtType.cap.copyWith(color: at.ink2)),
                  const SizedBox(height: 1),
                  Text(
                    text,
                    style: AtType.rowTitle.copyWith(
                      color: at.ink,
                      fontSize: 15,
                      height: 21 / 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
