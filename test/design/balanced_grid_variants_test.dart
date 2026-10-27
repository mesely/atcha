import 'package:atcha/design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _grid(
  int n, {
  double width = 312,
  PartialRow partialRow = PartialRow.stretch,
  bool evenRows = false,
  int columns = 3,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: BalancedGrid(
        columns: columns,
        minTileWidth: 72,
        runSpacing: 8,
        evenRows: evenRows,
        partialRow: partialRow,
        children: [
          for (var i = 0; i < n; i++)
            SizedBox(key: ValueKey('t$i'), height: 40),
        ],
      ),
    ),
  ),
);

Rect _at(WidgetTester t, int i) => t.getRect(find.byKey(ValueKey('t$i')));

void main() {
  testWidgets('centred: a short row keeps the column width and sits in the '
      'middle (medallions)', (tester) async {
    // Five in three columns, balanced: 3 + 2.
    await tester.pumpWidget(
      _grid(5, partialRow: PartialRow.center, evenRows: true),
    );
    final cell = _at(tester, 0).width;
    expect(cell, closeTo((312 - 24) / 3, 0.01));
    // The second row's two tiles are the same width as the first row's...
    expect(_at(tester, 3).width, closeTo(cell, 0.01));
    expect(_at(tester, 4).width, closeTo(cell, 0.01));
    // ...and the pair is centred under the three.
    final left = _at(tester, 3).left;
    final right = _at(tester, 4).right;
    expect(left + right, closeTo(312, 0.01));
  });

  testWidgets('even rows never end on a single orphan', (tester) async {
    // 7 in three columns: 3 + 2 + 2, not 3 + 3 + 1.
    await tester.pumpWidget(
      _grid(7, partialRow: PartialRow.center, evenRows: true),
    );
    expect(_at(tester, 5).top, _at(tester, 6).top);
    expect(_at(tester, 5).top, greaterThan(_at(tester, 2).top));
    expect(_at(tester, 3).top, _at(tester, 4).top);
  });

  testWidgets('stretched: five options are 2 + 2 + a full-width last', (
    tester,
  ) async {
    await tester.pumpWidget(_grid(5, columns: 2));
    expect(_at(tester, 4).width, 312);
    expect(_at(tester, 3).width, closeTo(150, 0.01));
  });

  testWidgets('narrow: a single column when only one tile fits', (
    tester,
  ) async {
    await tester.pumpWidget(_grid(3, width: 100));
    expect(_at(tester, 0).width, 100);
    expect(_at(tester, 2).width, 100);
  });

  testWidgets('every count from 1 to 14 leaves no half-empty accidental row', (
    tester,
  ) async {
    for (var n = 1; n <= 14; n++) {
      await tester.pumpWidget(
        _grid(n, partialRow: PartialRow.center, evenRows: true),
      );
      // Rows by their top; a last row of one tile is allowed only when the
      // whole grid is one tile.
      final tops = <double>{for (var i = 0; i < n; i++) _at(tester, i).top};
      if (n > 3) {
        final lastTop = tops.reduce((a, b) => a > b ? a : b);
        final inLast = [
          for (var i = 0; i < n; i++)
            if (_at(tester, i).top == lastTop) i,
        ];
        expect(inLast.length, greaterThan(1), reason: '$n tiles');
      }
    }
  });
}
