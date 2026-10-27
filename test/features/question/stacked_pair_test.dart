import 'package:atcha/design/design.dart';
import 'package:atcha/features/question/presentation/widgets/reveal_ceremony.dart';
import 'package:atcha/features/question/presentation/widgets/stacked_pair.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

void main() {
  testWidgets('the pair is as tall as its two papers less the overlap', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: StackedPair(
              overlap: 12,
              first: SizedBox(height: 100, width: 200),
              second: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(height: 70, width: 200),
              ),
            ),
          ),
        ),
      ),
    );
    final pair = find.byType(StackedPair);
    expect(tester.getSize(pair), const Size(300, 158));
    final boxes = find.descendant(of: pair, matching: find.byType(SizedBox));
    // Second tucked under the first's lower edge.
    expect(tester.getTopLeft(boxes.at(2)).dy - tester.getTopLeft(pair).dy, 88);
  });

  testWidgets('a voice keeps its face in the same place whatever it says', (
    tester,
  ) async {
    Widget card(String text) => VoiceCard(
      name: 'Defne',
      label: 'Defne',
      role: AvatarRole.you,
      text: text,
    );
    Future<Offset> faceOf(String text) async {
      await pumpScreen(
        tester,
        ProviderScope(
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(width: 262, child: card(text)),
              ),
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.text('Defne'));
    }

    final short = await faceOf('Kısa.');
    final long = await faceOf(
      'Hep aynı yere gidip aynı şarkıyı açıyoruz sanki. İkimizin de ezbere '
      'bildiği o şarkı ve daha niceleri, akşamüstleri.',
    );
    expect(long, short);
  });
}
