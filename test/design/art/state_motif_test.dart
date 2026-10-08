import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The drawn utility-state motifs, in both themes, on the world and on
/// paper. No text, so the golden doesn't depend on fonts.
void main() {
  Widget themed(
    AtchaThemeVariant v,
    Widget child, {
    bool reduceMotion = false,
  }) => MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Theme(
      data: buildAtchaTheme(v),
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    ),
  );

  Widget row(BuildContext context, {required bool paper}) {
    final colors = context.colors;
    final motifs = Wrap(
      spacing: 18,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final k in AtchaStateKind.values)
          AtchaStateMotif(
            k,
            size: 44,
            progress: k == AtchaStateKind.countdown ? 0.8 : 1,
          ),
        const AtchaPairLoader(),
        AtchaPairLoader(color: colors.onAction),
        // The loader through one loop: two circles in every frame.
        for (final phase in const [0.0, 0.125, 0.25, 0.375, 0.5, 0.75])
          CustomPaint(
            size: const Size(44 * 1.4, 44),
            painter: AtchaStatePainter(
              kind: AtchaStateKind.loading,
              t: AlwaysStoppedAnimation(phase),
              progress: 1,
              you: paper ? colors.onPaper : colors.textPrimary,
              partner: paper ? colors.roseDeep : colors.rose,
              gold: colors.champagne,
              danger: colors.error,
              onAccent: colors.onRose,
            ),
          ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(16),
      color: paper ? colors.paper : colors.backgroundPrimary,
      child: paper ? HeroScope(child: motifs) : motifs,
    );
  }

  testWidgets('every motif, both themes, world and paper', (tester) async {
    tester.view.physicalSize = const Size(1000, 2100);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Column(
        children: [
          for (final v in AtchaThemeVariant.values)
            themed(
              v,
              reduceMotion: true,
              Builder(
                builder: (context) => Column(
                  children: [
                    row(context, paper: false),
                    row(context, paper: true),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    await tester.pump();
    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/state_motifs.png'),
    );
  }, tags: 'golden');

  testWidgets('draw-in motifs settle; loading loops until removed', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        AtchaThemeVariant.red,
        const Center(child: AtchaStateMotif(AtchaStateKind.success)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(
      themed(AtchaThemeVariant.red, const Center(child: AtchaPairLoader())),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      themed(
        AtchaThemeVariant.red,
        reduceMotion: true,
        const Center(child: AtchaPairLoader()),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('motifs are decorative', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        AtchaThemeVariant.yellow,
        const Center(child: AtchaStateMotif(AtchaStateKind.error)),
      ),
    );
    expect(
      tester.getSemantics(find.byType(AtchaStateMotif)),
      isNot(matchesSemantics(isImage: true)),
    );
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });

  test('each kind has a canvas shape', () {
    for (final k in AtchaStateKind.values) {
      expect(k.aspect, inInclusiveRange(0.5, 2.5), reason: '$k');
    }
  });
}
