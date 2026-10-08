import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/golden.dart';
import '../helpers/pump.dart';

/// Regression tests for design-system defects reported by feature work.
void main() {
  const you = AnswerSide(name: 'Sen', role: AvatarRole.you);
  const partner = AnswerSide(name: 'Hilal', role: AvatarRole.partner);

  testWidgets('Toast text never inherits the missing-Material underline', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: AtchaButton.primary(
              label: 'Göster',
              onPressed: () => Toast.show(context, 'Kod kopyalandı'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Göster'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final text = tester.widget<RichText>(
      find.descendant(
        of: find.byType(AtchaToast),
        matching: find.byType(RichText),
      ),
    );
    final decoration = text.text.style?.decoration;
    expect(decoration == null || decoration == TextDecoration.none, isTrue);
    expect(text.text.style?.fontFamily, AtchaType.sansFamily);

    // Let the dismiss timer run out so nothing is pending at the end.
    await tester.pump(Toast.defaultDuration);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AtchaToast), findsNothing);
  });

  testWidgets('Toast over a real screen', (tester) async {
    await pumpScreen(
      tester,
      forGolden: true,
      Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AtchaSpace.gutter),
              child: AtchaButton.primary(
                label: 'Göster',
                onPressed: () => Toast.show(
                  context,
                  'Davet bağlantısı kopyalandı',
                  kind: ToastKind.success,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Göster'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await expectScreenGolden('toast_overlay', AtchaDevice.standard);
    await tester.pump(Toast.defaultDuration);
    await tester.pump(const Duration(seconds: 1));
  }, tags: 'golden');

  testWidgets('focused text field draws no inner theme outline', (
    tester,
  ) async {
    final area = TextEditingController();
    addTearDown(area.dispose);
    await pumpScreen(
      tester,
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(AtchaSpace.gutter),
          child: Column(
            children: [
              const AtchaTextField(label: 'Adın', autofocus: true),
              AtchaTextArea(maxLength: 100, controller: area),
            ],
          ),
        ),
      ),
    );
    final decorators = tester.widgetList<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(decorators, hasLength(2));
    final theme = Theme.of(tester.element(find.byType(AtchaTextField)));
    for (final d in decorators) {
      final resolved = d.decoration.applyDefaults(theme.inputDecorationTheme);
      expect(resolved.focusedBorder, InputBorder.none);
      expect(resolved.enabledBorder, InputBorder.none);
      expect(resolved.errorBorder, InputBorder.none);
      expect(resolved.filled, isFalse);
    }
  });

  testWidgets('avatars flip on paper', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: HeroCard(
          child: AtchaAvatar(name: 'Hilal', role: AvatarRole.partner),
        ),
      ),
    );
    final colors = AtchaColors.wine;
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(AtchaAvatar),
            matching: find.byType(Container),
          )
          .first,
    );
    final border = (box.decoration! as BoxDecoration).border! as Border;
    // The partner's rose ring deepens so it still reads on ivory.
    expect(border.top.color, colors.partnerOnPaper);
  });

  testWidgets('the you avatar never takes its initial from the "Sen" label', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Column(
          children: [
            AnswerHeader(
              side: AnswerSide(name: 'Sen', role: AvatarRole.you),
            ),
            AnswerHeader(
              side: AnswerSide(
                name: 'Sen',
                role: AvatarRole.you,
                initial: 'Selman',
              ),
            ),
            AnswerHeader(side: partner),
          ],
        ),
      ),
    );
    // No initial without a real name; the real name's letter with one; the
    // partner's from their name.
    expect(find.text('S'), findsOneWidget);
    expect(find.text('H'), findsOneWidget);
    final initials = tester
        .widgetList<Avatar>(find.byType(Avatar))
        .map((a) => Avatar.initialsOf(a.initial))
        .toList();
    expect(initials, ['', 'S', 'H']);
  });

  testWidgets('AnswerQuote collapses to maxLines with a trailing action', (
    tester,
  ) async {
    var edited = false;
    await pumpScreen(
      tester,
      Scaffold(
        body: AnswerQuote(
          side: you,
          text: 'Uzun bir cevap ' * 20,
          maxLines: 1,
          trailing: AtchaButton.tertiary(
            label: 'Düzenle',
            compact: true,
            onPressed: () => edited = true,
          ),
        ),
      ),
    );
    final quote = tester.widget<Text>(find.textContaining('Uzun bir cevap'));
    expect(quote.maxLines, 1);
    expect(quote.overflow, TextOverflow.ellipsis);
    await tester.tap(find.text('Düzenle'));
    expect(edited, isTrue);
  });

  testWidgets('AnswerPair indents the partner on phones', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(AtchaSpace.gutter),
          child: AnswerPair(
            you: you,
            yourAnswer: 'Pazar kahvaltısı.',
            partner: partner,
            partnerAnswer: 'Sahilde yürüyüş.',
            maxLines: 1,
          ),
        ),
      ),
    );
    final mine = tester.getTopLeft(find.text('Pazar kahvaltısı.'));
    final theirs = tester.getTopLeft(find.text('Sahilde yürüyüş.'));
    expect(theirs.dx - mine.dx, AtchaSpace.x3l);
    expect(theirs.dy, greaterThan(mine.dy));
  });

  testWidgets('QuestionCard is one tap target when given onPressed', (
    tester,
  ) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Scaffold(
        body: QuestionCard(
          eyebrow: const ['Bugün'],
          prompt: 'Bir pazar sabahı için ideal plan?',
          hero: false,
          onPressed: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Bir pazar sabahı için ideal plan?'));
    expect(taps, 1);
  });

  testWidgets('StatusLine shows a failure detail under its label', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: StatusLine(
          kind: StatusKind.failed,
          detail: 'Bağlantı yok.',
          onRetry: _noop,
        ),
      ),
    );
    expect(find.text('Bağlantı yok.'), findsOneWidget);
    final label = tester.getTopLeft(find.text('Gönderilemedi'));
    final detail = tester.getTopLeft(find.text('Bağlantı yok.'));
    expect(detail.dx, label.dx);
    expect(detail.dy, greaterThan(label.dy));
  });

  testWidgets('DateGutter shows the weekday inside a month section', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Scaffold(
        body: Column(
          children: [
            DateGutter(date: DateTime(2026, 10, 12), showWeekday: true),
            DateGutter(date: DateTime(2026, 10, 13)),
          ],
        ),
      ),
    );
    expect(find.text('PZT'), findsOneWidget);
    expect(find.text('EKİ'), findsOneWidget);
  });

  testWidgets('consecutive milestones share one rule', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: MilestoneEntry(
          numeral: '100',
          label: 'soru',
          date: '2 Eylül 2026',
          ruleAbove: false,
        ),
      ),
    );
    expect(find.text('2 Eylül 2026'), findsOneWidget);
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MilestoneEntry),
            matching: find.byType(Container),
          )
          .first,
    );
    final border = (box.decoration! as BoxDecoration).border! as Border;
    expect(border.top, BorderSide.none);
    expect(border.bottom.style, BorderStyle.solid);
  });

  for (final (scale, expected) in [(0.8, 112.0), (2.0, 112 * 1.2)]) {
    testWidgets('hero numeral at ${scale}x text is ${expected}dp', (
      tester,
    ) async {
      late TextScaler scaler;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            scaler = AtchaType.heroNumeralScaler(context);
            return const SizedBox();
          },
        ),
        textScale: scale,
      );
      expect(scaler.scale(112), closeTo(expected, 0.01));
    });
  }

  test(
    'the rose accent meets 4.5:1 on the wine page and card, and on paper',
    () {
      double contrast(Color a, Color b) {
        final la = a.computeLuminance();
        final lb = b.computeLuminance();
        final hi = la > lb ? la : lb;
        final lo = la > lb ? lb : la;
        return (hi + 0.05) / (lo + 0.05);
      }

      final c = AtchaColors.wine;
      expect(contrast(c.accentPrimary, c.backgroundPrimary), greaterThan(4.5));
      expect(contrast(c.accentPrimary, c.surfacePrimary), greaterThan(4.5));
      expect(contrast(c.accentPrimary, c.surfaceElevated), greaterThan(4.5));
      expect(contrast(c.accentOnInverse, c.surfaceInverse), greaterThan(4.5));
      // Light and dark system modes get the same identity palette.
      expect(identical(AtchaColors.light, AtchaColors.dark), isTrue);
    },
  );
}

void _noop() {}
