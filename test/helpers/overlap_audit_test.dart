import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'overlap_audit.dart';

/// The audit itself: art painted over text and text painted on art are
/// found, art beside text and a thin brush are not, and what cannot be seen
/// (offstage, transparent, clipped away) is left out.
void main() {
  const art = AssetImage('assets/atcha/cast/avatar_hilo.webp');
  const small = TextStyle(fontSize: 10);

  // Ahem draws every glyph a full em wide, so the lines below are exactly
  // 10 px per character.
  Future<void> pump(WidgetTester tester, List<Widget> layers) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 400,
            height: 200,
            child: Stack(children: layers),
          ),
        ),
      ),
    );
    // The picture has to be decoded to be seen on the pixels.
    await tester.runAsync(
      () => precacheImage(art, tester.element(find.byType(Stack).first)),
    );
    await tester.pump();
  }

  Widget picture(double left, double top) => Positioned(
    left: left,
    top: top,
    child: const Image(image: art, width: 100, height: 100),
  );

  Widget line(String text, double left, double top) => Positioned(
    left: left,
    top: top,
    child: Text(text, style: small),
  );

  testWidgets('art painted over a line of text is a finding', (tester) async {
    await pump(tester, [line('Günün sorusu', 20, 40), picture(10, 20)]);
    final found = await tester.runAsync(auditArtOverText).then((v) => v!);
    expect(found, hasLength(1), reason: '$found');
    expect(found.single.text, 'Günün sorusu');
    expect(found.single.onArt, isFalse);
    expect(found.single.coverage, greaterThan(.5));
  });

  testWidgets('text painted on art is a finding too', (tester) async {
    // (Ahem's letters are solid blocks that hide what is under them; its
    // spaces are clear, so half of this line shows the art through.)
    await pump(tester, [picture(10, 20), line('A A A A A A A A', 20, 40)]);
    final found = await tester.runAsync(auditArtOverText).then((v) => v!);
    expect(found, hasLength(1), reason: '$found');
    expect(found.single.onArt, isTrue);
  });

  testWidgets('art beside text is not a finding', (tester) async {
    await pump(tester, [picture(10, 20), line('Yanında yazı', 200, 40)]);
    expect(await tester.runAsync(auditArtOverText).then((v) => v!), isEmpty);
  });

  testWidgets('art hidden behind a card painted over it is not a finding', (
    tester,
  ) async {
    // The way the pair peeks over a paper: the card covers all but its top.
    await pump(tester, [
      picture(10, 0),
      const Positioned(
        left: 0,
        top: 50,
        width: 300,
        height: 100,
        child: ColoredBox(color: Color(0xFFFFFFFF)),
      ),
      line('Kartın üstündeki yazı', 20, 80),
    ]);
    expect(await tester.runAsync(auditArtOverText).then((v) => v!), isEmpty);
  });

  testWidgets('a wide box of a short line does not count, its glyphs do', (
    tester,
  ) async {
    // The paragraph is 300 wide (centred); the words only fill the middle.
    await pump(tester, [
      const Positioned(
        left: 0,
        top: 40,
        width: 300,
        child: Text('Kısa', style: small, textAlign: TextAlign.center),
      ),
      picture(0, 20),
    ]);
    // The word sits at 130..170; the art covers 0..100.
    expect(await tester.runAsync(auditArtOverText).then((v) => v!), isEmpty);
  });

  testWidgets('a thin brush of the art over a line of text is tolerated', (
    tester,
  ) async {
    // The line spans 20..200; the art starts at 192, so 8 px of 180 (4 %).
    await pump(tester, [line('Yazı satırı burada', 20, 40), picture(192, 20)]);
    expect(await tester.runAsync(auditArtOverText).then((v) => v!), isEmpty);
  });

  testWidgets('offstage, transparent and clipped-away art is not seen', (
    tester,
  ) async {
    await pump(tester, [
      line('Üç satır yazı', 20, 40),
      Positioned(left: 10, top: 20, child: Offstage(child: _Pic())),
      Positioned(left: 10, top: 20, child: Opacity(opacity: 0, child: _Pic())),
      Positioned(
        left: 10,
        top: 20,
        child: ClipRect(child: SizedBox(width: 0, height: 0, child: _Pic())),
      ),
    ]);
    expect(await tester.runAsync(auditArtOverText).then((v) => v!), isEmpty);
  });

  testWidgets('an unshown tab of an indexed stack is not seen', (tester) async {
    await pump(tester, [
      Positioned.fill(
        child: IndexedStack(
          children: [
            Stack(children: [line('Açık sekme', 20, 40)]),
            Stack(children: [picture(10, 20)]),
          ],
        ),
      ),
    ]);
    expect(await tester.runAsync(auditArtOverText).then((v) => v!), isEmpty);
  });
}

class _Pic extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Image(
    image: AssetImage('assets/atcha/cast/avatar_hilo.webp'),
    width: 100,
    height: 100,
  );
}
