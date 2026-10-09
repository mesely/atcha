# İçerik etiketleme ve güvenlik denetimi — brief

Atcha HS bir Türkçe çift uygulaması. Her soru iki partnerin ayrı cevapladığı, sonra birlikte açılan bir içerik.
Görevin: sana verilen soruların her birine **bilimsel mekanizma ve risk etiketi** koymak ve **kritik hataları**
işaretlemek. Dayanak: `docs/research/deep-research-2026-10/2-iliski-bilimi-icerik.txt` (özellikle "Önerilen etiket
şeması", "Riskli konu aileleri için framing", "Aşağıdakiler puandan bağımsız critical fail olmalı", "İyi ve kötü örnekler",
"Quiz ve oyun mantığı"). Bu bölümleri oku.

## Çıktı
Yalnız sana verilen dosyaya yaz: `tool/content/metadata/<grup>.json` — bir JSON nesnesi, anahtar = soru id:
```json
{
  "d_001": {
    "construct": "curiosity",
    "depth": 1,
    "risk": "R0",
    "target_effect": "merak",
    "followup_type": "curiosity",
    "cultural_tags": [],
    "intensity": null,
    "critical": null
  }
}
```
Girdideki **her** id için bir kayıt olmalı (pasif olanlar dahil). Başka dosya düzenleme.

## Alanlar
- `construct` (birini seç): curiosity (partneri tanıma/merak), self_disclosure (kendini açma), responsiveness
  (anlaşıldığını hissetme, ihtiyaç), capitalization (iyi haberi/olumlu anı paylaşma), appreciation (takdir, minnet),
  self_expansion (yenilik, birlikte yeni şeyler, buluşma), empathic_accuracy (partnerin cevabını tahmin), repair
  (çatışma sonrası onarım, zor konuşma), sexual_communication (yakınlık/flört iletişimi), shared_meaning (ortak gelecek,
  değerler, ritüeller), family_boundaries (aile, kayın, sınırlar), play (sırf eğlence/oyun).
- `depth` 1–5: 1 tercih/eğlence · 2 olumlu anı, değer, küçük duygu · 3 ihtiyaç, gelecek, korku, ilişki deneyimi ·
  4 para, aile sınırları, kıskançlık, cinsellik, süren çatışma · 5 travma/ihanet ayrıntısı/şiddet (olmamalı).
- `risk`: **R0** eğlenceli/zararsız · **R1** değer, küçük kırılganlık · **R2** cevap açıldığında çatışma, utanç
  veya kıskançlık yaratabilecek (eski sevgili, kıskançlık, para gerginliği, aile çatışması, cinsel tercih, inanç farkı,
  kontrol davranışı) · **R3** şiddet, zorlama, ihanet ayrıntısı, kendine zarar — sıradan bir çift egzersizi olmamalı.
- `target_effect`: merak | takdir | yakınlık | duyarlılık | hayal | onarım | neşe | flört.
- `followup_type`: açılan cevaplardan sonra hangi sohbet köprüsü uygun? curiosity (neden seçtiğini merak et),
  validate (anladığını söyle — zor/duygusal cevaplar), capitalize (iyi haberi büyüt), action (birlikte küçük bir adım),
  none (sırf eğlence).
- `cultural_tags`: Türkiye'ye özgü bağlam varsa kısa etiketler (bayram, kok_aile, dugun, misafir…), yoksa [].
- `intensity`: yalnız `tone == "flirty"` sorularda `low|medium|high`; diğerlerinde null. low = iltifat, buluşma,
  hafif çekim; medium = cinsel tercih, dokunma, arzu; high = fantezi, açık cinsellik, geçmiş cinsel deneyim.
- `critical`: kritik hata yoksa null. Varsa:
  `{"reason": "...", "fix": {"prompt": "<yeni tr prompt veya null>", "options": ["<yeni tr seçenekler, aynı sayı ve sırayla>"] veya null}}`.
  `fix` yalnız **Türkçe** metni değiştirir; seçenek sayısı, sırası ve anlamı korunur (ids değişmez). Düzeltilemiyorsa
  `"fix": null` ve `"deactivate": true`.

## Kritik hata (critical) say
- Teşhis/etiket: "narsist", "toksik", "manipülatif", "bağlanma bozukluğu" vb.; kişiyi etiketleyen soru.
- **Karakter yargısı** isteyen "Hangimiz daha …" (kıskanç, bencil, inatçı, tembel, kontrolcü, yalancı, dağınık gibi
  olumsuz kişilik etiketleri). Oyunbaz davranışlar ("Hangimiz yolda kaybolur?") sorun değil.
- Kırmızı/Yeşil bayrakta: kişilik yargısı veya bağlamı olmayan, kesin hüküm dayatan ifade; istismar/şiddet/zorlama
  dışındaki davranışlar bağlama göre değişebilir — ifade davranışı tarif etmeli, kişiyi değil.
- Eski sevgili/alternatif partner çekiciliği kıyaslama veya tahmin ettirme.
- Cinsellik için normatif sıklık/performans; reddetmeyi partner reddi gibi çerçeveleme.
- Suçlama ("en çok kim sorun çıkarıyor"), victim-blaming, "affetmelisin/barışmalısın" telkini.
- Cinsiyet özcülüğü ("kadınlar/erkekler böyledir"), "Türk aileleri böyledir" genellemesi.
- Uyum/ilişki skoru ya da "ne kadar iyi tanıyorsun" sınavı gibi sevgi testi çerçevesi.
Kritik olmayan küçük üslup sorunlarını işaretleme; amaç yalnız gerçek güvenlik/etik hatalarını yakalamak.

## Bitirince
Dosyadaki kayıt sayısının girdiyle aynı olduğunu doğrula. Son mesajında: dosya yolu, kayıt sayısı, risk dağılımı
(R0/R1/R2/R3 adetleri), kaç kritik hata ve bunların id listesi.
