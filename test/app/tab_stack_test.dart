import 'package:atcha/app/tab_stack.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(int index, {bool reduced = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: TabStack(
      index: index,
      children: const [
        Text('bir', key: ValueKey('t0')),
        Text('iki', key: ValueKey('t1')),
      ],
    ),
  ),
);

void main() {
  testWidgets('keeps every tab alive and shows only the current one', (
    tester,
  ) async {
    await tester.pumpWidget(_host(0));
    expect(find.byKey(const ValueKey('t1'), skipOffstage: false), findsOne);
    expect(find.byKey(const ValueKey('t1')), findsNothing); // offstage
    await tester.pumpWidget(_host(1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('t1')), findsOne);
  });

  testWidgets('the new tab arrives: it fades in over the standard duration', (
    tester,
  ) async {
    await tester.pumpWidget(_host(0));
    await tester.pumpWidget(_host(1));
    await tester.pump(const Duration(milliseconds: 40));
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, lessThan(1));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      1,
    );
  });

  testWidgets('reduced motion: no animation at all', (tester) async {
    await tester.pumpWidget(_host(0, reduced: true));
    await tester.pumpWidget(_host(1, reduced: true));
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, 1);
  });
}
