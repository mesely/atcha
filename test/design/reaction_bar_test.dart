import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

class _Harness extends StatefulWidget {
  const _Harness({this.initial});

  final AtchaReaction? initial;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late AtchaReaction? selected = widget.initial;
  final changes = <AtchaReaction?>[];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(AtchaSpace.gutter),
      child: ReactionBar(
        selected: selected,
        partnerName: 'Hilal',
        partnerReaction: AtchaReaction.letsTalk,
        onChanged: (r) => setState(() {
          changes.add(r);
          selected = r;
        }),
      ),
    ),
  );
}

void main() {
  testWidgets('tapping selects, tapping again clears', (tester) async {
    await pumpScreen(tester, const _Harness());
    final state = tester.state<_HarnessState>(find.byType(_Harness));

    await tester.tap(find.text('Bilmiyordum'));
    await tester.pump();
    expect(state.selected, AtchaReaction.didntKnow);

    await tester.tap(find.text('Ben de'));
    await tester.pump();
    expect(state.selected, AtchaReaction.meToo);

    await tester.tap(find.text('Ben de'));
    await tester.pump();
    expect(state.changes, [AtchaReaction.didntKnow, AtchaReaction.meToo, null]);
  });

  testWidgets('selection is exposed to assistive tech', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester, const _Harness(initial: AtchaReaction.heart));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sevdim')),
      matchesSemantics(
        label: 'Sevdim',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Konuşalım')),
      matchesSemantics(
        label: 'Konuşalım',
        isButton: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('partner reaction is shown as text', (tester) async {
    await pumpScreen(tester, const _Harness());
    expect(find.text('Hilal “Konuşalım” dedi.'), findsOneWidget);
  });

  testWidgets('one row of four on a 360 pt phone; the partner wears theirs', (
    tester,
  ) async {
    await pumpScreen(tester, const _Harness(), device: AtchaDevice.small);
    final tops = {
      for (final label in ['Sevdim', 'Ben de', 'Bilmiyordum', 'Konuşalım'])
        tester.getTopLeft(find.text(label)).dy,
    };
    expect(tops, hasLength(1), reason: 'a single row');
    // Their circle on their pick's disc, and once more beside the line.
    expect(
      find.byWidgetPredicate((w) => w is Avatar && w.initial == 'Hilal'),
      findsNWidgets(2),
    );
  });

  testWidgets('choosing lands with motion, then rests', (tester) async {
    await pumpScreen(tester, const _Harness());
    await tester.tap(find.text('Sevdim'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('every target is at least 48×48', (tester) async {
    await pumpScreen(tester, const _Harness());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('API values match the react RPC', (tester) async {
    expect(AtchaReaction.values.map((r) => r.apiValue), [
      'heart',
      'me_too',
      'didnt_know',
      'lets_talk',
    ]);
    expect(AtchaReaction.fromApi('lets_talk'), AtchaReaction.letsTalk);
    expect(AtchaReaction.fromApi(null), isNull);
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    for (final device in [
      AtchaDevice.small,
      AtchaDevice.standard,
      AtchaDevice.large,
    ]) {
      testWidgets('no overflow at ${scale}x on ${device.name}', (tester) async {
        await pumpScreen(
          tester,
          // The longest label selected (bold) is the widest case.
          const _Harness(initial: AtchaReaction.didntKnow),
          device: device,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        // Labels never break mid-word: each fits on one line.
        for (final label in ['Sevdim', 'Ben de', 'Bilmiyordum', 'Konuşalım']) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(
            paragraph
                .getBoxesForSelection(
                  TextSelection(baseOffset: 0, extentOffset: label.length),
                )
                .map((b) => b.top)
                .toSet(),
            hasLength(1),
            reason: '$label wrapped at ${scale}x',
          );
        }
      });
    }
  }
}
