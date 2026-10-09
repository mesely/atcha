import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

const _you = AnswerSide(name: 'Sen', role: AvatarRole.you);
const _partner = AnswerSide(name: 'Hilal', role: AvatarRole.partner);

Widget _pair({required bool animate, VoidCallback? onRevealed}) => Scaffold(
  body: Padding(
    padding: const EdgeInsets.all(AtchaSpace.gutter),
    child: RevealPair(
      you: _you,
      yourAnswer: 'Pazar sabahı.',
      partner: _partner,
      partnerAnswer: 'Bir yürüyüş.',
      animate: animate,
      onRevealed: onRevealed,
    ),
  ),
);

double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

Offset _offsetOf(WidgetTester tester, String text) => tester
    .widget<Transform>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Transform))
          .first,
    )
    .transform
    .getTranslation()
    .xy
    .let((v) => Offset(v.x, v.y));

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

void main() {
  late List<MethodCall> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
          return null;
        });
  });

  testWidgets('standard motion: staggered fade-up, then one haptic', (
    tester,
  ) async {
    var revealed = 0;
    await pumpScreen(
      tester,
      _pair(animate: true, onRevealed: () => revealed++),
      pumpFor: Duration.zero,
    );

    // Selection feedback is short: your quote starts before the partner's.
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacityOf(tester, 'Pazar sabahı.'), greaterThan(0));
    expect(_offsetOf(tester, 'Pazar sabahı.').dy, greaterThan(0));
    expect(_opacityOf(tester, 'Bir yürüyüş.'), 0);
    expect(haptics, isEmpty);

    await tester.pump(const Duration(milliseconds: 201));
    expect(_opacityOf(tester, 'Pazar sabahı.'), 1);
    expect(_opacityOf(tester, 'Bir yürüyüş.'), 1);
    expect(_offsetOf(tester, 'Bir yürüyüş.'), Offset.zero);
    expect(haptics.single.arguments, 'HapticFeedbackType.mediumImpact');
    expect(revealed, 1);
  });

  testWidgets('reduced motion: ≤120 ms crossfade, no travel', (tester) async {
    await pumpScreen(
      tester,
      _pair(animate: true),
      reduceMotion: true,
      pumpFor: Duration.zero,
    );
    await tester.pump(const Duration(milliseconds: 60));
    // Both quotes move together and never translate.
    expect(
      _opacityOf(tester, 'Pazar sabahı.'),
      _opacityOf(tester, 'Bir yürüyüş.'),
    );
    expect(_offsetOf(tester, 'Pazar sabahı.'), Offset.zero);
    expect(_offsetOf(tester, 'Bir yürüyüş.'), Offset.zero);

    await tester.pump(const Duration(milliseconds: 61));
    expect(_opacityOf(tester, 'Pazar sabahı.'), 1);
    expect(_opacityOf(tester, 'Bir yürüyüş.'), 1);
    await tester.pump(const Duration(milliseconds: 200));
    expect(haptics, hasLength(1));
  });

  testWidgets('animate: false renders settled with no haptic', (tester) async {
    await pumpScreen(tester, _pair(animate: false), pumpFor: Duration.zero);
    expect(_opacityOf(tester, 'Pazar sabahı.'), 1);
    expect(_opacityOf(tester, 'Bir yürüyüş.'), 1);
    await tester.pump(const Duration(seconds: 1));
    expect(haptics, isEmpty);
  });

  testWidgets('locked answer reads as hidden to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      const Scaffold(body: LockedAnswer(side: _partner, answered: false)),
    );
    expect(find.bySemanticsLabel('Hilal. Cevap gizli'), findsOneWidget);
    handle.dispose();
  });
}
