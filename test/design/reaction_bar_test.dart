import 'package:atcha/design/design.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

void main() {
  test('reaction input rejects markup and accepts user emoji', () {
    expect(isReactionEmoji('❤️'), isTrue);
    expect(isReactionEmoji('😂'), isTrue);
    expect(isReactionEmoji('<script>'), isFalse);
    expect(isReactionEmoji('plain text'), isFalse);
  });
  testWidgets('multiple selected emoji coexist and toggle independently', (
    tester,
  ) async {
    final changes = <(String, bool)>[];
    await pumpScreen(
      tester,
      EmojiReactionBar(
        reactions: const [
          AtchaEmojiReaction(emoji: '❤️', count: 1, mine: true),
          AtchaEmojiReaction(emoji: '😂', count: 2, mine: true, partner: true),
        ],
        onToggle: (e, on) => changes.add((e, on)),
      ),
    );
    await tester.tap(find.text('❤️'));
    await tester.pump();
    expect(changes, [('❤️', false)]);
    expect(find.text('😂'), findsOneWidget);
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets('reactions remain usable at ${scale}x', (tester) async {
      await pumpScreen(
        tester,
        EmojiReactionBar(
          reactions: const [
            AtchaEmojiReaction(
              emoji: '❤️',
              count: 2,
              mine: true,
              partner: true,
            ),
          ],
          onToggle: (_, _) {},
        ),
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
