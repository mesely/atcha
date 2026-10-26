import 'package:atcha/app/keyboard_dismiss.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(ScrollController c, FocusNode focus) => MaterialApp(
    home: Scaffold(
      body: KeyboardDismissOnDrag(
        child: Column(
          children: [
            TextField(key: const ValueKey('field'), focusNode: focus),
            Expanded(
              child: ListView(
                controller: c,
                children: [for (var i = 0; i < 40; i++) Text('row $i')],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('dragging a list closes the keyboard', (tester) async {
    final c = ScrollController();
    final focus = FocusNode();
    addTearDown(c.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(host(c, focus));
    await tester.showKeyboard(find.byKey(const ValueKey('field')));
    expect(focus.hasFocus, isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('a scroll the code starts keeps it', (tester) async {
    final c = ScrollController();
    final focus = FocusNode();
    addTearDown(c.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(host(c, focus));
    await tester.showKeyboard(find.byKey(const ValueKey('field')));
    c.jumpTo(200);
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });
}
