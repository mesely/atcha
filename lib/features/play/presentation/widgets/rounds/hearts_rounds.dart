import 'package:flutter/material.dart';

import '../../../../../core/text/tr_case.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/presentation/widgets/answer_frame.dart'
    show QuestionText;
import '../../../../question/presentation/widgets/hearts_rank.dart';
import '../../../../question/presentation/widgets/session_faces.dart';
import '../../play_format.dart' show TurkishCase, turkishCase;
import 'round_choices.dart';
import 'round_turn.dart';

/// Fark Ettim: a question about the other one on taped paper under their
/// face, with their name as its subject ("Hilal bu hafta seni ne kadar
/// güldürdü?"), and one to five hearts for them. They give you theirs; the
/// round's end shows who gave what.
class HeartsGiftComposer extends StatelessWidget {
  const HeartsGiftComposer({super.key, required this.turn});

  final RoundTurn turn;

  static const double _face = 84;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final large = roundLargeText(context);
    final face = large ? 56.0 : _face;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: face / 2),
          child: AtPaper(
            padding: EdgeInsets.fromLTRB(24, face / 2 + 16, 24, 26),
            tapes: [AtTapeSpec(turn.look.hue, left: 22, tilt: -4)],
            over: [
              Positioned(
                top: -face / 2,
                left: 0,
                right: 0,
                child: Center(
                  child: SessionFace(
                    partner: true,
                    size: face,
                    onPaper: true,
                    ringWidth: 3,
                  ),
                ),
              ),
            ],
            child: QuestionText(
              withSubject(turn.partnerName, turn.prompt(context)),
              size: 24,
              line: 30,
              color: at.ink,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 26),
        HeartsComposer(
          value: turn.scale,
          onChanged: (v) => turn.onChanged(ScaleAnswer(v)),
          minLabel: turn.scaleLabel(context, max: false),
          maxLabel: turn.scaleLabel(context, max: true),
          accent: at.hue(turn.look.hue).ink,
        ),
      ],
    );
  }
}

/// A Fark Ettim prompt (written without a name: "Bu hafta seni ne kadar
/// dinledi?") with [name] as its subject: "Hilal bu hafta seni ne kadar
/// dinledi?". A prompt that already names them stays as it is.
String withSubject(String name, String prompt) {
  final text = prompt.trimLeft();
  if (name.isEmpty || text.isEmpty || text.startsWith(name)) return prompt;
  final open = RegExp(r'^(<[^>]+>)*').firstMatch(text)!.group(0)!;
  final rest = text.substring(open.length);
  if (rest.isEmpty) return prompt;
  final first = String.fromCharCode(rest.runes.first);
  return '$name $open${trLower(first)}${rest.substring(first.length)}';
}

/// The result of a Fark Ettim card (on the round's paper): yours first ("Sen
/// Hilal’e"), then theirs ("Hilal sana"), each on one line with the giver's
/// face, who gave whom, and the hearts alone, and one warm line about the
/// two that never weighs one against the other.
class HeartsGiftReveal extends StatelessWidget {
  const HeartsGiftReveal({
    super.key,
    required this.given,
    required this.received,
    required this.partnerName,
    required this.myFace,
    required this.partnerFace,
    this.itemId = '',
  });

  /// The hearts you gave; null before you answered.
  final int? given;

  /// The hearts they gave you; null until they are open.
  final int? received;
  final String partnerName;
  final ImageProvider myFace;
  final ImageProvider partnerFace;
  final String itemId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final given = this.given;
    final received = this.received;
    final line = given == null || received == null
        ? null
        : heartsGiftLine(context, given: given, received: received);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Gift(
          face: myFace,
          from: l10n.heartsYouTo(
            _curly(turkishCase(partnerName, TurkishCase.dative)),
          ),
          said: given == null
              ? null
              : l10n.heartsGiven(
                  turkishCase(partnerName, TurkishCase.dative),
                  given,
                ),
          hearts: given,
        ),
        const SizedBox(height: 8),
        _Gift(
          face: partnerFace,
          from: l10n.heartsToYou(partnerName),
          said: received == null
              ? null
              : l10n.heartsReceived(partnerName, received),
          hearts: received,
        ),
        if (line != null) ...[
          const SizedBox(height: 10),
          Text(
            line,
            key: ValueKey('hearts-line-$itemId'),
            style: AtType.small.copyWith(
              color: at.ink2,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}

/// A name's case ending set with the typographic apostrophe: "Hilal’e".
String _curly(String text) => text.replaceAll("'", '\u2019');

/// One gift on one line: the giver's face, who gave whom ("Hilal sana"),
/// and the hearts; the number is only in the hearts (screen readers hear
/// [said]). Not open yet: the face alone, faded.
class _Gift extends StatelessWidget {
  const _Gift({
    required this.face,
    required this.from,
    required this.said,
    required this.hearts,
  });

  final ImageProvider face;
  final String from;
  final String? said;
  final int? hearts;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final disc = FaceDisc(image: face, size: 34, onPaper: true);
    final said = this.said;
    final hearts = this.hearts;
    if (said == null || hearts == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Opacity(opacity: .4, child: disc),
      );
    }
    return Semantics(
      label: said,
      excludeSemantics: true,
      child: Row(
        children: [
          disc,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              from,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AtType.small.copyWith(
                color: at.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          HeartsAnswer(value: hearts, size: 22, onPaper: true),
        ],
      ),
    );
  }
}

/// A warm line about two gifts of hearts: full, even, a quiet word when
/// both were few, and otherwise that there is a little distance between
/// them. Never who gave more.
String heartsGiftLine(
  BuildContext context, {
  required int given,
  required int received,
}) {
  final l10n = context.l10n;
  if (given >= 4 && received >= 4) return l10n.heartsLineGenerous;
  if (given <= 2 && received <= 2) return l10n.heartsLineFew;
  if (given == received) return l10n.heartsLineEven;
  return l10n.heartsLineApart;
}
