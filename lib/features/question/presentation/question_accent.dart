/// The board sets one word of a question in the serif italic ("Bizim bir
/// şarkımız olsa *hangisi* olurdu?"). The content has no markup, so the
/// accent is chosen here: the question word, if the sentence has one.
library;

// Longest first, so "ne kadar" wins over "ne"; the leftmost match wins
// overall. Letters are matched as Unicode letters so "kimse" or "nedense"
// are not taken for "kim" and "ne".
final RegExp _questionWord = RegExp(
  r'(?<![\p{L}\p{N}])('
  r'ne kadar|ne zaman|ne için|'
  r'hangisini|hangisine|hangisinde|hangisi|hangi|'
  r'nerelerde|nerede|nereye|nereden|nereyi|'
  r'nasıl|neden|niçin|niye|'
  r'kimin|kimi|kime|kimde|kim|'
  r'kaçıncı|kaç|'
  r'neyin|neyi|neye|neler|ne'
  r')(?![\p{L}\p{N}])',
  caseSensitive: false,
  unicode: true,
);

/// [prompt] with its question word wrapped as `<i>…</i>` for `atRich`, or
/// [prompt] unchanged when it has none (or is already marked).
String accentQuestion(String prompt) {
  if (prompt.contains('<i>')) return prompt;
  final m = _questionWord.firstMatch(prompt);
  if (m == null) return prompt;
  return '${prompt.substring(0, m.start)}<i>${m.group(0)}</i>'
      '${prompt.substring(m.end)}';
}
