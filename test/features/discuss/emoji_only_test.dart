import 'package:atcha/features/discuss/domain/emoji_only.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one to three emoji are counted, with or without spaces', () {
    expect(emojiOnlyCount('❤️'), 1);
    expect(emojiOnlyCount('😂😂'), 2);
    expect(emojiOnlyCount('🔥 🥵 😏'), 3);
    expect(emojiOnlyCount('  😍  '), 1);
  });

  test('flags, skin tones, joined emoji and keycaps are one each', () {
    expect(emojiOnlyCount('🇹🇷'), 1);
    expect(emojiOnlyCount('👍🏽'), 1);
    expect(emojiOnlyCount('👩‍❤️‍👨'), 1);
    expect(emojiOnlyCount('1️⃣'), 1);
    expect(emojiOnlyCount('🇹🇷🇹🇷👍🏽'), 3);
  });

  test('words, numbers, four emoji or nothing are ordinary messages', () {
    expect(emojiOnlyCount('merhaba'), isNull);
    expect(emojiOnlyCount('😂 haha'), isNull);
    expect(emojiOnlyCount('12'), isNull);
    expect(emojiOnlyCount('😂😂😂😂'), isNull);
    expect(emojiOnlyCount(''), isNull);
    expect(emojiOnlyCount('   '), isNull);
  });

  test('the more emoji, the smaller', () {
    expect(emojiOnlySize(1), greaterThan(emojiOnlySize(2)));
    expect(emojiOnlySize(2), greaterThan(emojiOnlySize(3)));
    expect(emojiOnlySize(3), greaterThan(16));
  });
}
