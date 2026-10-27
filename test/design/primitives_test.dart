import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

Widget _page(Widget child) => Scaffold(
  body: Padding(padding: const EdgeInsets.all(AtchaSpace.gutter), child: child),
);

void main() {
  late List<String> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        });
  });

  testWidgets('every route paints the wine backdrop beneath its page', (
    tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: Text('Bugün')));
    expect(
      find.ancestor(
        of: find.text('Bugün'),
        matching: find.byType(AtchaBackdrop),
      ),
      findsOneWidget,
    );
    final scaffold = Theme.of(tester.element(find.text('Bugün')));
    expect(scaffold.scaffoldBackgroundColor.a, 0);
  });

  testWidgets('code field: typing fills the boxes and completes once', (
    tester,
  ) async {
    final completed = <String>[];
    await pumpScreen(
      tester,
      _page(AtchaCodeField(length: 4, onCompleted: completed.add)),
    );
    await tester.enterText(find.byType(TextField), '48');
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(completed, isEmpty);
    await tester.enterText(find.byType(TextField), '482193');
    await tester.pump();
    // Limited to four characters.
    expect(completed, ['4821']);
    expect(find.text('9'), findsNothing);
  });

  testWidgets('answer tile: selection semantics and a selection tick', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpScreen(
      tester,
      _page(
        AnswerOptionTile(
          label: 'Erken kalkan',
          selected: true,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Erken kalkan')),
      matchesSemantics(
        label: 'Erken kalkan',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isInMutuallyExclusiveGroup: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(find.text('Erken kalkan'));
    await tester.pump();
    expect(taps, 1);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    handle.dispose();
  });

  testWidgets('switch toggles and reports its state', (tester) async {
    final handle = tester.ensureSemantics();
    var value = false;
    await pumpScreen(
      tester,
      StatefulBuilder(
        builder: (context, setState) => _page(
          Align(
            alignment: Alignment.topLeft,
            child: AtchaSwitch(
              value: value,
              semanticLabel: 'Hatırlatma',
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(AtchaSwitch));
    await tester.pump(const Duration(milliseconds: 500));
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Hatırlatma')),
      matchesSemantics(
        label: 'Hatırlatma',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('paired avatars: a missing partner is the waiting ring', (
    tester,
  ) async {
    await pumpScreen(tester, _page(const PairedAvatars(yourName: 'Selman')));
    final avatars = tester.widgetList<Avatar>(find.byType(Avatar)).toList();
    expect(avatars.map((a) => a.role), [AvatarRole.partner, AvatarRole.you]);
    expect(avatars.first.waiting, isTrue);
    expect(find.text('S'), findsOneWidget);
    // The waiting ring breathes; let it run, then leave.
    await tester.pump(const Duration(seconds: 1));
  });

  for (final (width, pill) in [(393.0, false), (900.0, true)]) {
    testWidgets(
      'nav bar at $width dp is ${pill ? 'a centred pill' : 'a floating capsule'}',
      (tester) async {
        await pumpScreen(
          tester,
          Scaffold(
            bottomNavigationBar: AtchaNavBar(
              currentIndex: 1,
              onSelected: (_) {},
              destinations: const [
                AtchaNavDestination(icon: AtchaIcons.today, label: 'Bugün'),
                AtchaNavDestination(icon: AtchaIcons.play, label: 'Oyna'),
                AtchaNavDestination(icon: AtchaIcons.us, label: 'Biz'),
              ],
            ),
          ),
          device: AtchaDevice(
            name: 'w',
            size: Size(width, 800),
            padding: const EdgeInsets.only(bottom: 20),
          ),
        );
        // 1.1: one solid paper shelf at every width (floating with a margin on
        // a phone, centred and narrower on a wide screen). No blur: a
        // backdrop filter under a scrolling page costs a GPU pass per frame.
        expect(find.byKey(const ValueKey('nav-shelf')), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);
        final capsule = tester.getRect(find.byKey(const ValueKey('nav-shelf')));
        expect(capsule.width, pill ? lessThan(width) : greaterThan(width - 40));
        expect(capsule.left, greaterThan(0));
        // The selected tab wears the fill glyph; the others stay regular.
        expect(find.byIcon(AtchaIcons.playFill), findsOneWidget);
        expect(find.byIcon(AtchaIcons.today), findsOneWidget);
        expect(find.byIcon(AtchaIcons.todayFill), findsNothing);
      },
    );
  }

  testWidgets('entrance preset: animates in, or renders still when reduced', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _page(const Text('Merhaba').atchaEntrance()),
      pumpFor: Duration.zero,
    );
    expect(find.byType(Animate), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Merhaba'), findsOneWidget);

    await pumpScreen(
      tester,
      _page(const Text('Sakin').atchaEntrance()),
      reduceMotion: true,
      pumpFor: Duration.zero,
    );
    expect(find.byType(Animate), findsNothing);
    expect(find.text('Sakin'), findsOneWidget);
  });

  testWidgets('shelf snaps to the nearest item after a drag', (tester) async {
    await pumpScreen(
      tester,
      Scaffold(
        body: AtchaShelf(
          itemCount: 8,
          itemWidth: 200,
          height: 120,
          itemBuilder: (context, i) =>
              ColoredBox(color: context.colors.wine700, child: Text('Raf $i')),
        ),
      ),
    );
    await tester.drag(find.text('Raf 1'), const Offset(-130, 0));
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
    expect(position % (200 + AtchaSpace.md), closeTo(0, 0.5));
  });

  test('family keys map to worlds', () {
    expect(AtchaFamily.fromKey('who_more'), AtchaFamily.whoMore);
    expect(AtchaFamily.fromKey('red_green'), AtchaFamily.redGreen);
    expect(AtchaFamily.fromKey('nope'), isNull);
    for (final f in AtchaFamily.values) {
      final world = AtchaColors.wine.family(f);
      expect(world.ink, isNot(world.deep));
    }
  });

  test('every vocabulary icon has a fill, and the family glyphs a duotone', () {
    for (final icon in [
      AtchaIcons.today,
      AtchaIcons.heart,
      AtchaIcons.save,
      AtchaIcons.lock,
    ]) {
      expect(AtchaIcons.fillOf(icon), isNot(icon));
    }
    for (final icon in [
      AtchaIcons.predict,
      AtchaIcons.whoMore,
      AtchaIcons.guides,
      AtchaIcons.crown,
    ]) {
      expect(AtchaIcons.duotoneOf(icon), isNotNull);
    }
    expect(AtchaIcons.fillOf(AtchaIcons.save), AtchaIcons.saved);
  });

  testWidgets('nav: slide a finger along the bar and the tab under it is '
      'chosen when you let go', (tester) async {
    var chosen = -1;
    await pumpScreen(
      tester,
      Scaffold(
        bottomNavigationBar: AtchaNavBar(
          currentIndex: 0,
          onSelected: (i) => chosen = i,
          destinations: const [
            AtchaNavDestination(icon: AtchaIcons.today, label: 'Bugün'),
            AtchaNavDestination(icon: AtchaIcons.play, label: 'Oyna'),
            AtchaNavDestination(icon: AtchaIcons.us, label: 'Biz'),
          ],
        ),
      ),
    );
    final bar = tester.getRect(find.byKey(const ValueKey('nav-shelf')));
    await tester.dragFrom(
      Offset(bar.left + 40, bar.center.dy),
      Offset(bar.width - 80, 0),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(chosen, 2);
  });
}
