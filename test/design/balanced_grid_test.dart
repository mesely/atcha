import 'package:atcha/design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rowSizes: never an accidental half-empty last row', () {
    expect(BalancedGrid.rowSizes(3, 2), [2, 1]);
    expect(BalancedGrid.rowSizes(5, 2), [2, 2, 1]);
    expect(BalancedGrid.rowSizes(4, 2), [2, 2]);
    expect(BalancedGrid.rowSizes(3, 2, evenRows: true), [2, 1]);
    expect(BalancedGrid.rowSizes(5, 3, evenRows: true), [3, 2]);
    expect(BalancedGrid.rowSizes(7, 3, evenRows: true), [3, 2, 2]);
    expect(BalancedGrid.rowSizes(1, 3), [1]);
    expect(BalancedGrid.rowSizes(0, 3), isEmpty);
  });

  testWidgets('the short last row stretches across the full width', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 320,
            child: BalancedGrid(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < 3; i++)
                  SizedBox(key: ValueKey('t$i'), height: 40),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const ValueKey('t0'))).width, 156);
    expect(tester.getSize(find.byKey(const ValueKey('t1'))).width, 156);
    // The third is not a half-width orphan: it spans the row.
    expect(tester.getSize(find.byKey(const ValueKey('t2'))).width, 320);
  });

  test('IllustratedPanel: the art yields to the text, never the reverse', () {
    // Wide: art takes its share but leaves the text its minimum.
    final wide = IllustratedPanel.artWidthFor(400);
    expect(wide, greaterThan(100));
    expect(400 - wide - AtchaSpace.md, greaterThanOrEqualTo(190));
    // Compact: no room for side-by-side, the art stacks (width 0).
    expect(IllustratedPanel.artWidthFor(260), 0);
  });

  testWidgets('IllustratedPanel stacks the art above the text when compact', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 240,
            child: IllustratedPanel(
              art: SizedBox(key: ValueKey('art'), width: 40, height: 40),
              child: SizedBox(key: ValueKey('text'), height: 30),
            ),
          ),
        ),
      ),
    );
    final art = tester.getRect(find.byKey(const ValueKey('art')));
    final text = tester.getRect(find.byKey(const ValueKey('text')));
    expect(art.bottom, lessThanOrEqualTo(text.top));
  });
}
