import 'package:flutter/material.dart';

import '../../design/art/art.dart';
import '../../design/design.dart';

/// The weekly game on Keşfet, in the "deep" shape (a larger scene card, not a
/// medallion or a tile): a paper held by tape in the game's hue, its name in
/// the serif, one sentence, and the pair in a small place of their own at its
/// side. The whole card is the button.
///
/// With large text or a narrow window the words take the whole card and the
/// scene yields (it never sits on the words).
class DeepGameCard extends StatelessWidget {
  const DeepGameCard({
    super.key,
    required this.title,
    required this.line,
    required this.hue,
    required this.scene,
    required this.onPressed,
    this.artKey,
    this.lineKey,
  });

  final String title;
  final String line;
  final AtHue hue;
  final AtchaLove scene;
  final VoidCallback onPressed;

  /// Keys of the scene and of the sentence (tests find them).
  final Key? artKey;
  final Key? lineKey;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return LayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final staged = c.maxWidth >= 300 && scale <= 1.3;
        final texts = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AtType.h3.copyWith(color: at.ink),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: 8),
            Text(
              line,
              key: lineKey,
              style: AtType.small.copyWith(color: at.ink2),
            ),
            const SizedBox(height: 14),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tone.ink,
                boxShadow: const [
                  BoxShadow(color: Color(0x47000000), offset: Offset(0, 2)),
                ],
              ),
              child: const AtIcon(
                AtIcons.chevR,
                size: 20,
                color: Color(0xFF2B0B17),
              ),
            ),
          ],
        );
        final body = staged
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 24, 8, 22),
                      child: texts,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 18, 18),
                    child: AtStage(
                      key: artKey,
                      radius: 18,
                      width: 112,
                      height: 168,
                      wall: tone.felt,
                      floor: const Color(0x33000000),
                      sceneHeightFactor: .92,
                      sceneBottomFactor: .04,
                      scene: SizedBox.expand(
                        child: Image.asset(
                          scene.asset,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                child: texts,
              );
        return Semantics(
          button: true,
          container: true,
          label: '$title. $line',
          onTap: onPressed,
          child: ExcludeSemantics(
            child: AtPaper(
              padding: EdgeInsets.zero,
              tapes: [AtTapeSpec(hue, left: 28, top: -10, tilt: -4, width: 72)],
              onPressed: onPressed,
              child: body,
            ),
          ),
        );
      },
    );
  }
}
