import 'review_items.dart';

/// The word or words of each prompt that are set in the serif italic on the
/// question page (the board's accent: "Birbirimize ne kadar *yakın*
/// hissettik?"). The prompt itself is data and stays untouched; this only
/// says which part of it carries the stress. A key missing here accents the
/// prompt's last word.
const Map<String, String> reviewAccents = {
  'rsp_02': 'anlaşıldığımı',
  'rsp_04': 'yanımda',
  'rsp_08': 'duyulmuş',
  'apr_01': 'takdir edildiğini',
  'apr_03': 'küçük şey',
  'apr_04': 'söylemediğin',
  'tme_01': 'kaliteliydi',
  'tme_02': 'yeni bir şey',
  'tme_03': 'en güzel',
  'tme_04': 'nasıl',
  'sup_01': 'desteklendiğimi',
  'sup_03': 'iyi gelir',
  'sup_04': 'yoran',
  'rep_01': 'barışabildik',
  'rep_05': 'nazik',
  'rep_09': 'konuşmak istediğin',
  'aff_01': 'yakın',
  'aff_03': 'yakınlık şekli',
  'aut_01': 'kendimiz',
  'aut_02': 'lazımdı',
  'lod_01': 'adil',
  'ext_02': 'girdi',
  'ext_03': 'rahat',
  'ext_07': 'sıkışmış',
  'dig_01': 'bölmedi',
  'fut_01': 'ortak bir hayal',
  'fut_04': 'ihtiyaç',
  'fut_07': 'değişti',
  'ply_02': 'güldüren',
  'opn_02': 'en güzel anı',
  'opn_04': 'yeni bir şey',
  'ctx_01': 'yakın',
  'ctx_04': 'daha iyi tanıdığımı',
  'ctx_07': 'yaklaştırdı',
};

/// [text] with the accent marked as `<i>…</i>` for `atRich`. [accent] is the
/// part to stress; the last word when null or not found.
String markAccent(String text, [String? accent]) {
  if (accent != null) {
    final at = text.indexOf(accent);
    if (at >= 0) {
      return '${text.substring(0, at)}<i>$accent</i>'
          '${text.substring(at + accent.length)}';
    }
  }
  final trimmed = text.trimRight();
  final tail = trimmed.length - trimmed.split(RegExp(r'\s+')).last.length;
  // The board sets the closing mark inside the italics ("anlatsan?").
  return '${trimmed.substring(0, tail)}<i>${trimmed.substring(tail)}</i>'
      '${text.substring(trimmed.length)}';
}

/// The question as it is set on its page, accent marked.
String markedPrompt(ReviewItem item) =>
    markAccent(item.prompt, reviewAccents[item.key]);

/// The same, short (reveal and summary).
String markedShortPrompt(ReviewItem item) =>
    markAccent(item.shortPrompt, reviewAccents[item.key]);
