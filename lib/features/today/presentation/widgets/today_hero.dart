import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../play/presentation/hub/atolye_looks.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../../question/presentation/widgets/answer_frame.dart';
import '../../../question/presentation/widgets/session_faces.dart';
import 'today_loop.dart';
import 'today_peek.dart';

/// Which of the board's four hero cards the day's open step is.
enum TodayHeroKind {
  /// Nobody has answered: the invitation (`bugun-invite`). Also the card of a
  /// quiz or a game that is yours to start.
  invite,

  /// You answered, your partner has not: the sealed envelope
  /// (`bugun-waiting`).
  waiting,

  /// Your partner answered, you have not (`bugun-partner`).
  partner,

  /// Both answered, not opened yet.
  ready,
}

/// The paper card of the day's open step, as the board draws it: stitched
/// paper held by a strip of tape, Hilo and Selo looking at it over its edge,
/// a small object stuck on its corner, the question (or the round's name) in
/// the serif, one line about the two of you and one action.
///
/// The card sits [gap] under whatever is above it, so the busts that peek over
/// its top edge have the air the board gives them.
class TodayHero extends StatelessWidget {
  const TodayHero({
    super.key,
    required this.entry,
    required this.kind,
    this.footer,
    this.sealedTitle,
    this.sealedBody,
    this.caption,
  });

  final TodayEntry entry;
  final TodayHeroKind kind;

  /// Under the action (the skip link, a line about your partner being here).
  final Widget? footer;

  /// The sealed strip's words (the waiting card).
  final String? sealedTitle;
  final String? sealedBody;

  /// The line beside the two faces (the invitation and a round's card).
  final String? caption;

  bool get _question => entry.slot == TodaySlot.question;

  /// What stands on the card's corner: by the topic for the question, by the
  /// family for a round.
  (String, AtHue) get _sticker {
    if (!_question) {
      final look = gameLook(entry.gameTypeId ?? '');
      return (look.object ?? 'star', look.hue);
    }
    return switch (kind) {
      TodayHeroKind.partner => ('letter', AtHue.cini),
      TodayHeroKind.ready => ('letter', AtHue.saffron),
      _ => topicSticker(entry.topicId),
    };
  }

  /// The tape's hue: one per kind of card.
  AtHue get _tapeHue {
    if (!_question) return gameLook(entry.gameTypeId ?? '').hue;
    return switch (kind) {
      TodayHeroKind.waiting => AtHue.rose,
      TodayHeroKind.partner => AtHue.cini,
      TodayHeroKind.ready => AtHue.nar,
      TodayHeroKind.invite => AtHue.saffron,
    };
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final e = entry;
    final waiting = kind == TodayHeroKind.waiting;
    final partner = kind == TodayHeroKind.partner;
    final ready = kind == TodayHeroKind.ready;
    final invite = kind == TodayHeroKind.invite;

    // The board's numbers per card.
    final radius = invite ? 24.0 : 22.0;
    // A footer is a 48 pt target of its own, so it takes the card's bottom
    // padding with it (the board's link sits 16 pt under the button).
    final padding = waiting
        ? const EdgeInsets.fromLTRB(24, 26, 24, 24)
        : EdgeInsets.fromLTRB(26, 28, 26, footer == null ? 22 : 6);
    final size = waiting ? 24.0 : 29.0;
    final line = waiting ? 30.0 : 35.0;
    final (object, objectHue) = _sticker;
    final tape = _tapeHue;

    final AtTapeSpec tapeSpec;
    final peek = peekFor(e, kind);
    switch (kind) {
      case TodayHeroKind.waiting:
        tapeSpec = AtTapeSpec(tape, right: 30, tilt: 4);
      case TodayHeroKind.partner:
        tapeSpec = AtTapeSpec(tape, right: 34, tilt: 5);
      case TodayHeroKind.ready:
        // Left of the busts, so the tape never lies on a face.
        tapeSpec = AtTapeSpec(tape, left: 26, tilt: -4);
      case TodayHeroKind.invite:
        tapeSpec = AtTapeSpec(
          tape,
          left: -16,
          top: -6,
          tilt: -40,
          width: 64,
          height: 22,
        );
    }

    final sticker = switch (kind) {
      TodayHeroKind.waiting => null,
      TodayHeroKind.partner ||
      TodayHeroKind.ready => (right: -14.0, top: 36.0, tilt: 8.0, size: 78.0),
      TodayHeroKind.invite => (right: -12.0, top: -28.0, tilt: 9.0, size: 66.0),
    };

    return LayoutBuilder(
      builder: (context, c) {
        final inner = c.maxWidth - padding.horizontal;
        return AtPaper(
          key: ValueKey('today-focus-${e.slot.name}'),
          radius: radius,
          padding: padding,
          tapes: [tapeSpec],
          under: [peek],
          over: [
            if (sticker != null)
              Positioned(
                right: sticker.right,
                top: sticker.top,
                child: AtSticker(
                  tilt: sticker.tilt,
                  child: AtObject(object, objectHue, size: sticker.size),
                ),
              ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: AtEyebrow(e.label, onPaper: true)),
                  if (e.locked) const AtchaPlusPill(onPaper: true, dense: true),
                ],
              ),
              SizedBox(height: waiting ? 10 : 12),
              QuestionText(
                e.title,
                size: size,
                line: line,
                color: at.ink,
                accent: _question,
                maxWidth: partner || ready
                    ? (inner < 270 ? inner : 270)
                    : inner,
              ),
              SizedBox(height: waiting ? 18 : (partner || ready ? 20 : 18)),
              if (waiting)
                _SealedStrip(title: sealedTitle ?? '', body: sealedBody ?? '')
              else ...[
                if (caption != null) ...[
                  Row(
                    children: [
                      const SessionAvPair(size: 26, onPaper: true),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            caption!,
                            style: AtType.cap.copyWith(color: at.ink2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
                AtButton(
                  key: ValueKey('today-focus-cta-${e.slot.name}'),
                  label: e.cta,
                  icon: e.locked ? AtIcons.key : null,
                  onPressed: e.onOpen,
                ),
                if (footer != null) ...[
                  const SizedBox(height: 4),
                  Center(child: footer),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Who looks over the edge of the day's open card, and how: the board's
/// placement per kind of card (the waiting card has your partner alone, the
/// card your partner opened has you, a round has one of you).
TodayPeek peekFor(TodayEntry e, TodayHeroKind kind) {
  final question = e.slot == TodaySlot.question;
  switch (kind) {
    case TodayHeroKind.waiting:
      return const TodayPeek(
        who: AtPeekWho.selo,
        size: 104,
        tilt: 4,
        left: 34,
        alt: true,
      );
    case TodayHeroKind.partner:
      return const TodayPeek(who: AtPeekWho.hilo, size: 104, tilt: 4);
    case TodayHeroKind.ready:
      return const TodayPeek(left: 150, alt: true);
    case TodayHeroKind.invite:
      return question
          ? const TodayPeek(left: 150)
          : TodayPeek(
              who: e.slot == TodaySlot.quiz ? AtPeekWho.hilo : AtPeekWho.selo,
              size: 104,
              tilt: 4,
              left: e.slot == TodaySlot.quiz ? 40 : 34,
              alt: true,
            );
  }
}

/// "Senin cevabın mühürlendi": the sealed envelope and what it means, in the
/// card of a question you answered.
class _SealedStrip extends StatelessWidget {
  const _SealedStrip({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $body',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: at.ink.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const AtObject('letter', AtHue.rose, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AtType.small.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 19 / 14,
                      color: at.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: AtType.cap.copyWith(color: at.ink2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The object stuck on the corner of the day's question, by its topic: the
/// board's own pairs (a mug for the everyday, a camera for memories …); a
/// topic it does not know takes one from its look.
(String, AtHue) topicSticker(String? packId) {
  const known = <String, (String, AtHue)>{
    'gunluk': ('mug', AtHue.saffron),
    'anilar': ('camera', AtHue.kraft),
    'takdir_minnet': ('letter', AtHue.rose),
    'para': ('piggy', AtHue.sage),
    'aile': ('tree', AtHue.cini),
    'onarim_baglanma': ('mend', AtHue.nar),
    'gelecek': ('ring', AtHue.lav),
    'eglenceli': ('balloons', AtHue.coral),
    'romantik': ('ring', AtHue.rose),
    'iletisim': ('headphones', AtHue.cini),
    'derin': ('moon', AtHue.lav),
  };
  if (packId == null) return ('mug', AtHue.saffron);
  final k = known[packId];
  if (k != null) return k;
  const cycle = ['headphones', 'camera', 'sunset', 'balloons', 'star', 'cake'];
  final h = packId.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  return (cycle[h % cycle.length], topicLook(packId).hue);
}
