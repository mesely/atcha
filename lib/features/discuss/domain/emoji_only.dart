/// How many emoji a message is made of when it is nothing but one to three
/// emoji (spaces aside), else null: the chat shows those large, without a
/// bubble, as a messages app does (one is biggest, three the smallest).
int? emojiOnlyCount(String text) {
  final r = [
    for (final u in text.runes)
      if (!_space(u)) u,
  ];
  var count = 0;
  var i = 0;
  while (i < r.length) {
    final first = r[i];
    if (!_pictograph(first) && !_keycap(r, i)) return null;
    count++;
    if (count > 3) return null;
    // A flag is two regional indicators; the rest of the cluster is
    // modifiers: variation selector, keycap, skin tone, tag, joiner + emoji.
    i += _regional(first) && i + 1 < r.length && _regional(r[i + 1]) ? 2 : 1;
    while (i < r.length) {
      final n = r[i];
      if (n == 0xFE0F ||
          n == 0x20E3 ||
          (n >= 0x1F3FB && n <= 0x1F3FF) ||
          (n >= 0xE0020 && n <= 0xE007F)) {
        i++;
      } else if (n == 0x200D && i + 1 < r.length && _pictograph(r[i + 1])) {
        i += 2;
      } else {
        break;
      }
    }
  }
  return count == 0 ? null : count;
}

/// The size for [count] emoji (1..3): the more of them, the smaller.
double emojiOnlySize(int count) => switch (count) {
  1 => 56,
  2 => 44,
  _ => 36,
};

bool _space(int r) =>
    r == 0x20 || r == 0x09 || r == 0x0A || r == 0x0D || r == 0xA0;

bool _regional(int r) => r >= 0x1F1E6 && r <= 0x1F1FF;

/// 1️⃣ #️⃣ *️⃣: a digit, # or * followed by an optional selector and the keycap.
bool _keycap(List<int> r, int i) {
  final b = r[i];
  if (!((b >= 0x30 && b <= 0x39) || b == 0x23 || b == 0x2A)) return false;
  var j = i + 1;
  if (j < r.length && r[j] == 0xFE0F) j++;
  return j < r.length && r[j] == 0x20E3;
}

bool _pictograph(int r) =>
    (r >= 0x1F300 && r <= 0x1FAFF) ||
    (r >= 0x1F000 && r <= 0x1F2FF) ||
    (r >= 0x2600 && r <= 0x27BF) ||
    (r >= 0x2B00 && r <= 0x2BFF) ||
    (r >= 0x2300 && r <= 0x23FF) ||
    (r >= 0x25A0 && r <= 0x25FF) ||
    r == 0x00A9 ||
    r == 0x00AE ||
    r == 0x203C ||
    r == 0x2049 ||
    r == 0x2122 ||
    r == 0x2139 ||
    r == 0x2194 ||
    r == 0x21A9 ||
    r == 0x24C2 ||
    r == 0x2934 ||
    r == 0x2935 ||
    r == 0x3030 ||
    r == 0x303D ||
    r == 0x3297 ||
    r == 0x3299;
