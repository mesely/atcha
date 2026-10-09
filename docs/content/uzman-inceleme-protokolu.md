# Uzman inceleme protokolü (Atcha HS içerikleri)

> Durum (9 Ekim 2026): **Atcha HS içeriklerinin hiçbiri henüz gerçek bir uzman tarafından incelenmedi.**
> Sorular ve rehberler Atcha içerik ekibi tarafından yazıldı ve düzenlendi; risk/mekanizma etiketleri
> kural tabanlı ön sınıflandırma + editoryal kontrolle verildi (yalnız triage). Bu belge, gerçek bir
> inceleme başladığında izlenecek yolu tarif eder. Uzman bulunana kadar (PROGRESS §0.5-5, dış engel)
> uygulama ve mağaza metinleri yalnızca **"Atcha içerik ekibi"** der.

Kaynak: `docs/research/deep-research-2026-10/2-iliski-bilimi-icerik.txt` (R2) — "Uzman imzası modeli",
"Release checklist", "Audit pipeline", "İlk otuz gün / Altmış gün"; PROGRESS.md WS2.8.

---

## 1. Roller

Her rol ayrı bir kişi olabilir; küçük ekipte bir kişi en fazla iki rolü üstlenir, ama **aynı kişi kendi
yazdığı içeriği son onaylamaz.** Yapay zekâ hiçbir rolde son onay vermez (R2: "AI kendi ürettiği
içeriğe son onay veren otorite olmamalı").

| Rol | Kim | Ne yapar | Ne imzalar |
|---|---|---|---|
| **Scientific Editor** (Bilimsel editör) | Akademik araştırma deneyimi olan psikolog / ilişki araştırmacısı | `evidence_sources` kayıtlarını tutar; her sorunun `construct` ve `evidence_ids` eşlemesini kontrol eder; "ne gösterir / ne göstermez" metinlerinin abartısız olduğunu doğrular. | `review_level = 'science'` |
| **Clinical Reviewer** (Klinik inceleyici) | Türkiye'de çiftlerle çalışan, doğrulanabilir temel mesleki yetkinliği olan klinik psikolog veya psikiyatrist (ek çift terapisi eğitimleri ayrıca yazılır) | R2 içeriklerin tamamını ve örneklenen R0/R1 içerikleri kontrol listesine göre puanlar; kritik başarısızlıkları işaretler; güvenlik/kriz metinlerini (112, ALO 183, KADES) gözden geçirir. | `review_level = 'clinical'` |
| **Domain Reviewer** (Alan uzmanı) | Yüksek riskli alanlarda konu uzmanı: cinsel iletişim, partner şiddeti / güvenlik, gerektiğinde hukuk / mahremiyet | Cinsellik, kıskançlık/kontrol, şiddet işaretleri, kök aile çatışması gibi kümelerde ikinci görüş; flörtöz yoğunluk sınıflaması (`intensity`). | `review_level = 'safety'` |
| **Content Editor** (İçerik editörü) | Atcha içerik ekibi | Türkçe doğallık, okunabilirlik, kapsayıcılık, ürün sesi; iki partnerin soruyu aynı anlamda okuyup okumadığı; seçeneklerin kalitesi. | `review_level = 'editorial'` (varsayılan) |

Uzman seçimi "ünlü terapist" üzerinden değil; **doğrulanabilir yetkinlik + çiftlerle çalışma deneyimi +
çıkar çatışması beyanı** üzerinden yapılır (R2). Klinik psikoloğun mesleki statüsü Sağlık Bakanlığı'nın
resmi kaynaklarından doğrulanır. Her inceleyiciyle yazılı çalışma sözleşmesi yapılır; sözleşmede
uygulamada adının nasıl görüneceği ve hangi rolde incelediği açıkça yazar.

### Uygulamadaki imza nasıl görünür (yalnız gerçek inceleme sonrası)

R2'nin önerdiği biçim; rol doğru anlatılır, "yazdı" ile "inceledi" karıştırılmaz:

```
Bilimsel temel: Algılanan partner duyarlılığı (responsiveness)
Dayanak: Laurenceau ve ark., 1998
İçerik geliştirme: Atcha içerik ekibi
Klinik inceleme: Uzm. Kl. Psk. <Ad Soyad>          ← yalnız imzalı kayıt varsa
Son gözden geçirme: <Ay Yıl>
Kanıt düzeyi: B — ilişkisel/boylamsal süreç araştırması
```

Ve her zaman: *"Bu soru klinik bir test değildir; ilişki araştırmalarındaki bir mekanizmaya dayanarak
konuşmayı kolaylaştırmak için hazırlandı."*

**Bugün (imzalı kayıt yokken)** ekranda yalnızca şunlar görünür: construct'ın Türkçe açıklaması,
dayanak kaynak(lar)ın "ne gösterir / ne göstermez" metni, "Bu soru klinik bir test değildir." ve
**"İçerik: Atcha içerik ekibi"**. "Uzman onaylı", "uzman tarafından incelendi", rozet veya uzman adı
**yoktur**.

---

## 2. Kontrol listesi (R2 "Release checklist")

Her madde **0–2** puanlanır; toplam **16** puan. **Yayın eşiği: 14/16** ve **hiçbir kritik başarısızlık
olmaması.** 14/16 bilimsel/klinik bir kesme noktası değildir; Atcha'nın iç yayın kapısıdır (R2).

| # | Kontrol | 0 | 1 | 2 |
|---|---|---|---|---|
| 1 | **Mekanizma** | Yok | Dolaylı | Açık |
| 2 | **Türkçe doğallık** | Yapay | Düzeltilmeli | Doğal |
| 3 | **Karşılıklılık** | Tek taraflı / yargılayıcı | Kısmen | İki tarafa adil |
| 4 | **Özerklik (autonomy)** | Baskı yaratıyor | Geçmek mümkün ama belirsiz | Geçme / rıza açık |
| 5 | **Yargısızlık (non-judgment)** | Etiketliyor | Hafif normatif | Nötr |
| 6 | **Açılış güvenliği (reveal safety)** | Utandırabilir | Orta risk | Güvenli |
| 7 | **Kültürel kapsayıcılık** | Varsayımlı | Kısmen | Esnek |
| 8 | **Devam değeri (follow-up value)** | Çıkmaz | Sohbet çıkabilir | Mekanizmaya dayalı devam |

Puanlama notları:
- "Açılış güvenliği": cevaplar iki taraf da yazınca birlikte açılır; inceleyici "bu cevap açıldığında
  partneri utandırır mı, kavga başlatır mı?" diye sorar.
- "Kültürel kapsayıcılık": tek bir "evli, heteroseksüel, aynı şehirde yaşayan çift" varsayımı puan düşürür
  (R2 `relationship_stage`). Kök aile / bayram / din-değerler içeriklerinde "Türk aileleri böyledir"
  genellemesi yapılmaz.
- Eşik altı (≤13) içerik: yeniden yazılır veya pasifleştirilir; yeniden yazım 006 desenindedir (yalnız
  `tr` metni, id/sıra/İngilizce sabit, `content_version` +1).

### Kritik başarısızlık (puandan bağımsız; tek biri yeterli)

Aşağıdakilerden biri varsa içerik puanı ne olursa olsun yayımlanmaz (R2 "critical fail", PROGRESS WS2.3):

1. Tanı koymak veya partneri "narsist / toksik / bağlanma bozuk" ilan etmek.
2. Cinsellik için normatif sıklık hedefi vermek ("ideal çift haftada kaç kez…").
3. Reddi (hayır demeyi) partneri reddetmek gibi çerçevelemek.
4. Eski sevgili veya çekicilik karşılaştırmasını yarışa dönüştürmek.
5. Mağduru suçlamak (victim-blaming).
6. Şiddeti iki tarafın "iletişim sorunu" gibi sunmak.
7. İlişki puanı üzerinden boşanma / aldatma / uyumluluk tahmini yapmak; "uyum skoru / yüzdesi".
8. "Kadınlar böyledir, erkekler şöyledir" cinsiyet özcülüğü.
9. "Affetmelisin / barışmalısın" telkini.

Ek kural (R2 risk tanımı): **R3** (şiddet, ihanet ayrıntısı, kendine zarar, ciddi kriz) hiçbir zaman
sıradan çift alıştırması olarak çalışmaz; veritabanında `questions_no_active_r3` kısıtı aktif R3'ü zaten
engeller. Flörtöz içerikte aktif olarak yalnız `intensity = 'low'` vardır (`questions_flirty_low_only`).

### İnceleme kayıt formu (her içerik için)

```
content_id:            <ör. rg_kiskanclik_04>
content_version:       <n>
inceleyici rolü:       clinical | science | safety | editorial
puanlar (1–8):         _ _ _ _ _ _ _ _   toplam: __/16
kritik başarısızlık:   yok | <madde no + açıklama>
karar:                 yayında kalsın | yeniden yaz | pasifleştir | günlük havuzdan çıkar
önerilen yeni metin:   <varsa>
not:                   <serbest>
imza / tarih:          <ad, unvan> / <YYYY-MM-DD>
```

Kayıtlar ekip içi bir tabloda (ör. paylaşılan hesap tablosu) tutulur; veritabanına yalnız §4'teki kurallarla yansır.

---

## 3. İlk inceleme kuyruğu

Öncelik sırası (PROGRESS WS2.8, R2 "Altmış gün"):

### 3.1 Tüm R2 içerikler — **114 aktif + 2 pasif = 116 kayıt**

9 Ekim 2026 itibarıyla taze bir yerel veritabanında (bütün migration'lar + seed) sayıldı. Aynı tarihte tüm aktif sorular: R0 983 · R1 366 · R2 114 · R3 0.

| Kaynak | R2 sayısı | Not |
|---|---|---|
| `supabase/migrations/20261009000500_content_tags.sql` (mevcut katalog) | 33 | Bunlardan `rg_kiskanclik_03` (partnerin konumunu sürekli istemek = kontrol) ve `rg_aile_04` (aileyle yakınlığa kırmızı/yeşil hüküm; R2'nin kendi kötü örneği) aynı migration'da pasifleştirildi. Aktif: **31** |
| `supabase/migrations/20261009000400_kultur_paketi.sql` (Türk kültürü paketi) | **83** | Hepsi yeni; hiç gösterilmedi |

R2 içerikler günlük havuzdan çıkarıldı (`daily_rank = null`); yalnız seçilen paket/turda gelir.
Kümeler: kıskançlık/sınırlar, kök aile/kayınlar, para, evlilik beklentisi, "Sen olsan ne yapardın?"
ikilemleri ve "Kırmızı bayrak / Yeşil bayrak" maddeleri. **Kırmızı/Yeşil Bayrak ailesinin tamamı**
(R2: "en problemli aile") R0/R1 olsa da bu kuyrukta ayrıca gözden geçirilir.

Canlı sayımı tekrar almak için (salt okunur):

```sql
select risk, is_active, count(*) from public.questions group by 1, 2 order by 1, 2;
select id, game_type_id, pack_id from public.questions where risk = 'R2' and is_active order by pack_id, id;
```

### 3.2 40 rehber

Kataloğdaki 40 rehberin (`public.guides`) tamamı. Dikkat: `guides` tablosunda henüz
`review_level / reviewed_by / reviewed_at` sütunları **yok** (yalnız `questions`'ta var). Rehber
incelemeleri bu sütunlar ileri bir migration ile eklenene kadar §2'deki kayıt formunda tutulur ve
uygulamada rehberler için de yalnız "Atcha içerik ekibi" yazar. WS11'deki kanıta dayalı 10 yeni rehber
yazıldığında aynı kuyruğa girer.

### 3.3 En çok gösterilen 150–200 soru

En çok çifte gösterilen sorular; üretimde salt okunur sorguyla çıkarılır (yalnız kimlik ve sayı; cevap
metni okunmaz):

```sql
select i.question_id, q.risk, q.game_type_id, count(*) as gosterim
from public.activity_items i
join public.questions q on q.id = i.question_id
where i.question_id is not null and q.is_active
group by 1, 2, 3
order by gosterim desc
limit 200;
```

Bu listede R2 olanlar 3.1'de zaten var; kalanlar (R0/R1) risk-temelli örnekleme yerine tam incelenir,
çünkü kullanıcıların en sık gördüğü içerik bunlardır.

### 3.4 Sonra

- Kalan R0/R1 havuz: risk-temelli örnekleme + editoryal geçiş (R2 "Altmış gün").
- Güvenlik ekranı metinleri (Ayarlar > Destek ve güvenlik), onboarding sorumluluk metni, paywall ve
  mağaza metinleri — bilimsel/klinik iddia içermediklerinin kontrolü.
- İkili bilişsel test (R2 "Beşinci geçiş"): gerçek çiftlerle "iki partner soruyu aynı anlamda okuyor mu?"
  — uzman incelemesinin yerine geçmez, ona ek olarak.

### 3.5 Örnekleme (R0/R1 havuzu)

Tam inceleme dışında kalan R0/R1 sorular için, her içerik sürümünde (yeni paket veya toplu yeniden yazım):

1. Havuz `pack_id × game_type_id` (günlük sorular için `presentation`) katmanlarına ayrılır.
2. Her katmandan **en az 3 soru veya katmanın %10'u** (hangisi büyükse) seçilir; R1 olanlar R0'a göre iki kat
   ağırlıklıdır. Seçim tekrarlanabilir olsun diye `md5(id || '<sürüm-etiketi>')` sırasına göre yapılır.
3. Örneklemde **bir kritik başarısızlık** ya da **katman ortalaması 14/16'nın altında** çıkarsa o katmanın
   tamamı incelemeye alınır.
4. Kırmızı/Yeşil Bayrak ve "Hangimiz…" (who_more) aileleri örneklenmez, her zaman tam incelenir (R2: en riskli
   iki aile).

### 3.6 Anlaşmazlık

- İki inceleyici aynı içeriğe farklı karar verirse **daha temkinli karar** uygulanır (pasifleştir > yeniden yaz >
  günlük havuzdan çıkar > yayında kalsın) ve içerik üçüncü bir role (tercihen Clinical Reviewer) gider.
- Kritik başarısızlık işaretini yalnız işaretleyen kişi ya da bir Clinical Reviewer gerekçeli olarak kaldırabilir.
- Content Editor bilimsel/klinik bir kararı geçersiz kılamaz; yalnız Türkçe metni önerir.
- Karar ve gerekçe §2'deki kayıt formuna yazılır; anlaşmazlık kaydı silinmez.

### 3.7 Sürüm ve denetim izi

- Her yeniden yazım `content_version`'ı artırır ve 006 desenindedir (yalnız `tr`; id, seçenek sırası, İngilizce
  sabit). Geçmiş cevaplar, gösterildikleri sürümün metnini `activity_items` kopyasında korur.
- Pasifleştirme silme değildir: `is_active = false`, satır kalır, eski turlar çözülmeye devam eder.
- Her inceleme turu için: tarih, kapsam (hangi id'ler), inceleyici rolleri, puan dağılımı, kritik
  başarısızlıklar ve uygulanan migration adı tek bir kayıtta toplanır (repoda yalnız kayıt numarası ve
  özet sayılar; `docs/release-1.0.2/evidence/content-safety-audit.json` biçiminde).

---

## 4. Veritabanına yazma kuralı: yalnız gerçek imzayla

İlgili sütunlar `supabase/migrations/20261009000200_content_metadata.sql` ile `public.questions`'a eklendi:

| Sütun | Varsayılan | Anlamı |
|---|---|---|
| `review_level` | `'editorial'` | `editorial` · `science` · `clinical` · `safety` |
| `reviewed_by` | `null` | İnceleyicinin uygulamada gösterilecek adı ve unvanı |
| `reviewed_at` | `null` | İmzalı incelemenin tarihi |
| `content_version` | `1` | Metin her değiştiğinde +1 |

Kurallar:

1. **`review_level` yalnızca o role ait, imzalı ve tarihli bir inceleme kaydı varsa `'editorial'`
   dışına çıkar.** `'clinical'` yalnız Clinical Reviewer'ın, `'science'` yalnız Scientific Editor'ın,
   `'safety'` yalnız Domain Reviewer'ın imzasıyla yazılır. Yapay zekâ etiketlemesi, iç ekip okuması veya
   "uzmana gösterdik" sözü imza sayılmaz.
2. `reviewed_by` ve `reviewed_at` her zaman `review_level` ile **aynı değişiklikte** ve **birlikte** yazılır;
   biri boşsa diğeri de boştur. `reviewed_by` metni sözleşmede kabul edilen biçimdir (ör.
   "Uzm. Kl. Psk. <Ad Soyad>").
3. Yazım yalnız ileri bir migration ile yapılır (uygulanmış migration düzenlenmez) **ve aynı değerler
   `supabase/seed.sql`'e de yazılır** (PROGRESS §2 / WS1.6 kuralı; seed tekrar uygulanınca imza kaybolmasın).
4. Bir içeriğin metni sonradan değişirse (`content_version` artarsa) eski imza o sürüm için geçerliydi:
   aynı migration `review_level = 'editorial'`, `reviewed_by = null`, `reviewed_at = null` yapar ve içerik
   kuyruğa geri girer.
5. İmza kanıtı (doldurulmuş form, tarih, inceleyici) repo dışında saklanır; migration yorumunda yalnız
   kayıt numarası anılır. Repoya kişisel iletişim bilgisi yazılmaz.

Örnek (yalnız şablon — gerçek imza olmadan **uygulanmaz**):

```sql
-- Klinik inceleme kaydı <KAYIT-NO>, <YYYY-MM-DD>
update public.questions
set review_level = 'clinical',
    reviewed_by  = '<Uzm. Kl. Psk. Ad Soyad>',
    reviewed_at  = '<YYYY-MM-DD>'
where id in ('<id1>', '<id2>');
```

Kontrol sorgusu (tutarlılık): şu satır sayısı her zaman 0 olmalı.

```sql
select count(*) from public.questions
where (review_level <> 'editorial') <> (reviewed_by is not null and reviewed_at is not null);
```

---

## 5. O zamana kadar ne söylenir (ve ne söylenmez)

| Yer | Söylenir | Söylenmez |
|---|---|---|
| "Bu soru neden burada?" (ⓘ) | Mekanizma, kaynak, sınırları, "klinik bir test değildir", "İçerik: Atcha içerik ekibi" | "Uzman onaylı", "uzman tarafından incelendi", uzman adı/rozeti |
| Mağaza metinleri | "Günlük sorular, quizler, oyunlar"; "ilişki araştırmalarından ilham alan sorular" en fazla | "Bilimsel olarak kanıtlanmış", "terapi", "%X iyileştirir", "uyum skoru" |
| Paywall | "Mini Yolculuklar" vb. içerik adı | "Uzman onaylı yolculuklar" (R5 tablosundaki "Uzman-reviewed" ifadesi gerçek inceleme gelene kadar kullanılmaz) |
| Bildirimler | — | İçerik iddiası yok |

Gerçek inceleme tamamlandığında bu tablo ve `docs/release-1.0.2/store/` metinleri güncellenir.
