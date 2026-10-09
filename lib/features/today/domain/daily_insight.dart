/// Editorial micro-insights, not an intervention or guaranteed benefit.
/// Primary-source concepts and limitations: docs/1.0.3_DAILY_INSIGHTS.md.
const dailyInsightPool = <String, List<String>>{
  'curiosity': [
    'Birbirinizin günlük dünyasını merak etmek, yakınlığı destekleyebilir.',
    'Küçük bir ayrıntıyı paylaşmak, birbirinizi anlamanıza yardımcı olabilir.',
    'Anlaşıldığını hissetmek, birlikte konuşmayı kolaylaştırabilir.',
    'Cevabın arkasındaki duyguyu dinlemek, yakınlığa yer açabilir.',
  ],
  'gratitude': [
    'Küçük bir iyiliği fark etmek, takdir edildiğini hissettirebilir.',
    'Neye teşekkür ettiğini söylemek, aranızdaki sıcaklığı destekleyebilir.',
    'Günlük emeği görmek, birbirinizi değerli hissetmenize yardımcı olabilir.',
  ],
  'goodnews': [
    'Güzel bir habere birlikte sevinmek, yakınlığı destekleyebilir.',
    'Sevincini merakla dinlemek, partnerini anlaşılmış hissettirebilir.',
    'İyi giden küçük şeyleri paylaşmak, ortak sevincinize yer açabilir.',
  ],
  'memory': [
    'Güzel anıları paylaşmak, ortak hikâyenizi canlı tutmaya yardımcı olabilir.',
    'Aynı anıyı farklı ayrıntılarıyla hatırlamak, yeni bir sohbet açabilir.',
    'Birlikte yaşadığınız bir anı konuşmak, yakınlığı destekleyebilir.',
  ],
  'novelty': [
    'Birlikte yeni bir şey denemek, paylaştığınız zamanı canlandırabilir.',
    'Küçük bir ortak keşif, birlikte keyif almanıza yardımcı olabilir.',
    'Alışılmışın dışına birlikte çıkmak, yeni bir sohbet açabilir.',
  ],
  'repair': [
    'Zor bir konuşmadan sonra sakinleşmek, yeniden yakınlaşmaya yer açabilir.',
    'Birbirinizin duygusunu dinlemek, onarımı kolaylaştırabilir.',
    'Konuşmaya sakin bir anda dönmek, birbirinizi anlamanıza yardımcı olabilir.',
  ],
};

String dailyInsight({
  required String coupleId,
  required DateTime day,
  String? topic,
  bool english = false,
}) {
  final key = (topic ?? '').toLowerCase();
  final family = key.contains('takdir') || key.contains('grat')
      ? 'gratitude'
      : key.contains('haber') || key.contains('good')
      ? 'goodnews'
      : key.contains('anı') || key.contains('memory')
      ? 'memory'
      : key.contains('onar') || key.contains('repair') || key.contains('iletis')
      ? 'repair'
      : key.contains('macer') ||
            key.contains('novel') ||
            key.contains('seyahat')
      ? 'novelty'
      : 'curiosity';
  final pool = dailyInsightPool[family]!;
  final stable = '$coupleId|$family'.codeUnits.fold<int>(
    7,
    (a, b) => (a * 31 + b) & 0x7fffffff,
  );
  final ordinal = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2020)).inDays;
  if (english) {
    return [
      'Listening with curiosity can help you feel understood.',
      'Sharing a small detail can make room for closeness.',
      'Taking an interest in each other’s day can support connection.',
    ][(stable + ordinal) % 3];
  }
  return pool[(stable + ordinal) % pool.length];
}
