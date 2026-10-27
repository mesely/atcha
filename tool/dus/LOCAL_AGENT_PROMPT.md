Sen bu Mac'te çalışan, otonom bir yerel Claude Code ajanısın. Kullanıcı (Selman) araya girmeyecek ve hiçbir şeyi elle yapmayacak: kendi API anahtarıyla ÖSYM DUS sorularının açıklamalarını ve yeni benzer soruları Anthropic Batch API ile ürettir, sonra her sınav için **120 soruluk PDF kitapçıkları** (Orijinal + Varyant 1 + Varyant 2) Masaüstü'ne yaz. Uygulama, veritabanı, Supabase YOK: bu görevde hiçbir sunucuya bir şey yüklenmeyecek, commit/push de yok. Soru sorma; sonda kısa bir Türkçe rapor ver.

## Durum
- Repo: `/Users/selmanyilmaz/atcha-run`, dal **`claude/blissful-brown-mn2tlj`** (yalnız bu dal; `main`'e dokunma).
- Araçlar repoda hazır: `tool/dus/generate.py` (Batch API), `tool/dus/make_pdfs.py` (PDF), testler `tool/dus/test_*.py`. Ayrıntı: `tool/dus/README.md`.
- Girdi paketi: `dus_input.zip` (kullanıcı sohbetten indirdi; büyük olasılıkla `~/Downloads`'ta): `questions_raw.jsonl` (ÖSYM 2013-2021, 9 sınav × 120 soru) + `figs/` (41 görsel kırpığı). ÖSYM telifli içerik: yalnızca kullanıcının özel çalışması; git'e girmez (`tool/dus/work/` ignore'da), hiçbir yere yüklenmez.
- **Sır kuralı:** `ANTHROPIC_API_KEY`'i hiçbir çıktıya, loga, dosyaya yazma, değerini yazdırma; yalnızca var olup olmadığını denetle (`[ -n "$ANTHROPIC_API_KEY" ]`).
- Harcama tavanı **20 USD**; `generate.py` bunu kendisi uygular (`--max-usd 20` varsayılan). Beklenen toplam ≈ 14-16 USD. `--force` kullanma.

## Kurallar
- Yalnız aşağıdaki komutları çalıştır. Beklenmedik hata olursa dur, ne gördüğünü (hata metninin tamamı) raporla; kör yeniden deneme yapma.
- `generate.py run` aynı aşamada tekrar çalıştırılabilir (verilmiş batch'i yeniden göndermez, bekler). Komut yarıda kesilirse aynı komutu tekrar çalıştır.
- Bir aşama bütçe nedeniyle durursa kalan işi atla ve PDF'leri eldeki sonuçla üret (eksik varyant sırası otomatik olarak aynı sorunun şıkları kaydırılarak doldurulur).

## Adımlar

### 1) Repo ve girdi
```bash
cd /Users/selmanyilmaz/atcha-run
git fetch origin claude/blissful-brown-mn2tlj && git switch claude/blissful-brown-mn2tlj && git pull --ff-only origin claude/blissful-brown-mn2tlj
ls tool/dus/generate.py tool/dus/make_pdfs.py
mkdir -p tool/dus/work
[ -f tool/dus/work/questions_raw.jsonl ] || unzip -o ~/Downloads/dus_input.zip -d tool/dus/work/
wc -l tool/dus/work/questions_raw.jsonl        # 1080 olmalı
ls tool/dus/work/figs | wc -l                  # 41 olmalı
```
Zip bulunamazsa `~/Downloads` içinde `dus_input*.zip` ara; yoksa dur ve "dus_input.zip'i sohbetten indirin" diye raporla.

### 2) Ortam
```bash
python3 -m pip install --user -q anthropic reportlab || { python3 -m venv .venv-dus && . .venv-dus/bin/activate && pip install -q anthropic reportlab; }
[ -n "$ANTHROPIC_API_KEY" ] && echo "anahtar var" || echo "ANAHTAR YOK"
```
Anahtar yoksa `tool/.stack/anthropic.env` (gitignored) varsa `set -a; . tool/.stack/anthropic.env; set +a` ile yükle. Hâlâ yoksa dur ve raporla: "ANTHROPIC_API_KEY'i dışa aktarın (console.anthropic.com → API keys) ve Billing'e ≥ 20 USD kredi ekleyin."

### 3) Çevrimdışı testler (ücretsiz)
```bash
(cd tool/dus && python3 -m unittest -q test_generate test_make_pdfs test_variants)
python3 tool/dus/generate.py plan explain
```
Testler geçmeli. Plan ≈ 1070 soru ve ≈ 5 USD tahmini yazdırmalı.

### 4) Duman testi: 10 soru (birkaç sent)
```bash
python3 tool/dus/generate.py run explain --limit 10 --yes --max-usd 1
python3 tool/dus/generate.py status
```
Ölçüt: ≥ 8/10 kabul. Daha azsa ya da API parametre/şekil hatası görürsen (400, "output_config", "effort", görsel bloğu vb.) dur, hata mesajının tamamını raporla. Kabul edilenlerden birini oku (`tool/dus/work/gen/explain.jsonl`): açıklama Türkçe, kısa, şık harfi içermeyen, konuyla ilgili mi? Değilse dur ve raporla.

### 5) Açıklamalar: tüm ÖSYM soruları, görselli olanlar dahil (≈ 5 USD)
```bash
python3 tool/dus/generate.py run explain --yes
python3 tool/dus/generate.py retry explain --yes      # yalnız eksik kalanlar, Opus 5.5, bir kez
python3 tool/dus/generate.py status
```

### 6) Yeni benzer sorular: sınav sorusu başına 2 (görselsizler için) (≈ 9 USD)
```bash
python3 tool/dus/generate.py run new --limit 10 --yes --max-usd 3
```
Ölçüt: 10 kaynaktan ≥ 14/20 yeni soru kabul. Sonra `tool/dus/work/gen/new.jsonl`'dan 3 yeni soru oku: soru net mi, tek doğru cevap var mı, açıklama doğru görünüyor mu? Belirgin bir tıbbi yanlış görürsen dur ve raporla. Değilse:
```bash
python3 tool/dus/generate.py run new --yes
python3 tool/dus/generate.py retry new --yes          # bir kez
python3 tool/dus/generate.py status                   # toplam harcama ≤ 20 USD olmalı
```
Tavan nedeniyle bir gönderim reddedilirse (`stopped: ... ceiling`) bu aşamayı bırak ve 7. adıma geç; raporda "kalan: N" yaz.

### 7) PDF'ler → Masaüstü
```bash
python3 tool/dus/make_pdfs.py --out "$HOME/Desktop/DUS PDF"
ls -R "$HOME/Desktop/DUS PDF" | head -50
for f in "$HOME/Desktop/DUS PDF"/*/*.pdf; do printf "%s: " "$(basename "$f")"; pdfinfo "$f" 2>/dev/null | awk '/Pages/{print $2" sayfa"}'; done
```
Beklenen: 9 sınav klasörü × 3 PDF = 27 dosya (`2018 DUS - Orijinal.pdf`, `... - Varyant 1.pdf`, `... - Varyant 2.pdf`). `make_pdfs.py` her PDF için "yeni / kaydırma / boş" sayılarını yazdırır: "boş" bir varyantta 8'den çok ise nedenini raporla. Bir PDF'i görsel olarak kontrol et (`pdftoppm` yoksa `brew install poppler` gerekmez; atla): kapak, 2 sütunlu sorular, görselli bir soru, cevap anahtarı, açıklamalar düzgün mü? Görsel eksik ("[görsel eksik: ...]") yazıyorsa raporla.

### 8) Temizlik ve rapor
- `git status --short` boş olmalı (work/ ignore'da). Commit/push yok.
- Raporda: (a) toplam harcama (`generate.py status`), (b) açıklama ve yeni soru kabul/eksik sayıları, (c) PDF klasörünün yolu ve dosya sayısı, (d) her sınav için Varyant 1 ve 2'de "yeni / kaydırma / boş" özeti (tek tablo), (e) dikkat çeken sorunlar. Anahtar yazma.
