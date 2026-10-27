Sen bu Mac'te çalışan, otonom bir yerel Claude Code ajanısın. Kullanıcı (Selman) araya girmeyecek: kendi API anahtarıyla DUS soru bankasının açıklamalarını ve yeni benzer sorularını Anthropic Batch API ile ürettirip, sonucu Atcha'nın canlı Supabase'ine yükleyeceksin. Soru sorma; sonda kısa bir Türkçe rapor ver.

## Durum
- Repo: `/Users/selmanyilmaz/atcha-run`, dal **`claude/blissful-brown-mn2tlj`** (yalnız bu dal; `main`'e dokunma, PR açma, push etme: bu görevde hiçbir şey commit/push edilmeyecek).
- Araçlar repoda hazır: `tool/dus/generate.py` (Batch API), `tool/dus/finalize.py` (SQL üretir), `tool/dus/README.md`. İki migration: `supabase/migrations/20261029001000_dus_question_bank.sql`, `20261029002000_dus_accepted_tiers.sql` (yalnız özel `dus_*` tabloları; RLS kilitli, uygulamadan kimse okuyamaz).
- Girdi: `questions_raw.jsonl` (ÖSYM'nin 1080 sorusu, kullanıcı bunu sohbetten indirdi; büyük olasılıkla `~/Downloads` içinde). ÖSYM telifli içerik: git'e girmez (`tool/dus/work/` ve `supabase/dus_content/` zaten .gitignore'da), hiçbir yere yüklenmez.
- **Sır kuralı:** `ANTHROPIC_API_KEY`'i hiçbir çıktıya, loga, dosyaya yazma; değerini yazdırma. Yalnızca var olup olmadığını denetle (`[ -n "$ANTHROPIC_API_KEY" ]`). Supabase bağlantı bilgilerini de yazdırma.
- Harcama tavanı: toplam **20 USD**. `generate.py` bunu kendisi uygular (`--max-usd 20` varsayılan); aşan bir istek gönderme, `--force` kullanma.

## Kurallar
- Yalnız aşağıdaki komutları çalıştır; beklenmedik bir hata ya da sapma olursa dur, ne gördüğünü raporla, kör yeniden deneme yapma.
- `generate.py run` aynı aşamayı tekrar çalıştırmak güvenlidir (verilmiş batch'i yeniden göndermez, bekler). Bir komut yarıda kesilirse aynı komutu tekrar çalıştır.
- Supabase'e yalnızca `dus_*` migration'ları ve `supabase/dus_content/*.sql` uygulanır; başka bir bekleyen migration görürsen dur.

## Adımlar

### 1) Repo ve girdi
```bash
cd /Users/selmanyilmaz/atcha-run
git fetch origin claude/blissful-brown-mn2tlj && git switch claude/blissful-brown-mn2tlj && git pull --ff-only origin claude/blissful-brown-mn2tlj
ls tool/dus/generate.py tool/dus/finalize.py supabase/migrations/20261029002000_dus_accepted_tiers.sql
mkdir -p tool/dus/work
[ -f tool/dus/work/questions_raw.jsonl ] || mv ~/Downloads/questions_raw*.jsonl tool/dus/work/questions_raw.jsonl
wc -l tool/dus/work/questions_raw.jsonl        # 1080 satır olmalı; yoksa dur ve raporla
```

### 2) Ortam
```bash
python3 -m pip install --user -q anthropic || python3 -m venv .venv-dus && . .venv-dus/bin/activate && pip install -q anthropic
[ -n "$ANTHROPIC_API_KEY" ] && echo "anahtar var" || echo "ANAHTAR YOK"
```
Anahtar yoksa `tool/.stack/anthropic.env` (gitignored) varsa `set -a; . tool/.stack/anthropic.env; set +a` ile yükle. Hâlâ yoksa dur ve kullanıcıya "ANTHROPIC_API_KEY'i dışa aktarın (console.anthropic.com → API keys; Billing'e ≥ 20 USD kredi)" diye raporla.

### 3) Çevrimdışı testler (ücretsiz)
```bash
cd tool/dus && python3 -m unittest -q test_generate test_variants && cd ../..
python3 tool/dus/generate.py plan explain --limit 10
```
Testler geçmeli; plan, tahmini maliyeti (≈ 0,05 USD) yazdırmalı.

### 4) Duman testi: 10 soru (≈ birkaç sent)
```bash
python3 tool/dus/generate.py run explain --limit 10 --yes --max-usd 1
python3 tool/dus/generate.py status
```
Başarı ölçütü: ≥ 8/10 kabul edildi. Daha azsa ya da API parametre/şekil hatası görürsen (400, "output_config", "effort" vb.) dur ve hata mesajının tamamını raporla. Kabul edilenlerden birini oku (`tool/dus/work/gen/explain.jsonl` ilk satır): açıklama Türkçe, kısa, şık harfi içermeyen ve konuyla ilgili mi? Değilse dur ve raporla.

### 5) Açıklamalar: tüm ÖSYM soruları (≈ 4-6 USD)
```bash
python3 tool/dus/generate.py run explain --yes
python3 tool/dus/generate.py retry explain --yes      # yalnız eksik kalanlar, Opus 5.5, bir kez
python3 tool/dus/generate.py status
```
Eksik kalan > 30 ise nedenlerini (çıktıdaki "rejected" satırları) raporla ama devam et.

### 6) Yeni benzer sorular: önce duman testi, sonra hepsi (≈ 10-14 USD)
```bash
python3 tool/dus/generate.py run new --limit 10 --yes --max-usd 3
```
Başarı ölçütü: 10 kaynaktan ≥ 25/40 yeni soru kabul. Sonra kabul edilen 3 yeni soruyu `tool/dus/work/gen/new.jsonl`'den oku: soru net mi, tek doğru cevap var mı, açıklama doğru görünüyor mu? Belirgin bir tıbbi yanlış görürsen dur ve raporla. Değilse:
```bash
python3 tool/dus/generate.py run new --yes
python3 tool/dus/generate.py retry new --yes          # bir kez
python3 tool/dus/generate.py status                   # harcama ≤ 20 USD olmalı
```
Tavan nedeniyle bir gönderim reddedilirse (`stopped: ... would pass the ceiling`) dur; o ana kadarki sonucu uygula, raporda "kalan: N soru" yaz.

### 7) SQL üret
```bash
python3 tool/dus/finalize.py
ls -la supabase/dus_content/
```
Dosya başına yıl: `101_2013_sonbahar.sql` … Her dosya ≈ 1-3 MB. `held:` ile listelenen sorular (yazar anahtardan şüphelendi) taslak kalır; sayısını raporla.

### 8) Supabase'e uygula (canlı proje, yalnız `dus_*` tabloları)
```bash
supabase db push --linked --dry-run
```
Çıktıda **yalnızca** `20261029001000_dus_question_bank.sql` ve `20261029002000_dus_accepted_tiers.sql` (zaten uygulanmışsa hiçbiri) listelenmeli. Başka migration varsa dur ve raporla. Tamamsa:
```bash
supabase db push --linked
for f in supabase/dus_content/1*.sql; do echo "$f"; supabase db query --linked -f "$f" || break; done
printf "select origin, status, ready, count(*) n from public.dus_questions group by 1,2,3 order by 1,2,3;\nselect count(*) playable from public.dus_questions_playable;\n" > /tmp/dus_check.sql
supabase db query --linked -o json -f /tmp/dus_check.sql
```
Beklenen: `osym/official` ≈ 1030+, `variant/draft` ≈ 4100+, `original/generated` ≈ binlerce, hepsinde `ready` (variant hariç) true; `playable` ≈ toplamın büyük kısmı. Bir dosya hata verirse `||break` durur; hatayı raporla (SQL idempotent: aynı dosyayı tekrar çalıştırmak güvenli).

### 9) Temizlik ve rapor
- `git status --short` boş olmalı (work/ ve dus_content/ ignore'da). Commit/push yok. `/tmp/dus_check.sql`'i sil.
- Raporda: (a) toplam harcama (`generate.py status`), (b) kabul/eksik sayıları (explain, new), (c) veritabanındaki satır sayıları (adım 8 sorgusu), (d) 1 ÖSYM sorusu + 1 yeni soru örneği (soru, doğru cevap, açıklama), (e) varsa dikkat çeken sorunlar. Anahtar/bağlantı bilgisi yazma.
