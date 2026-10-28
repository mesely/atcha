Sen bu Mac'te çalışan, otonom bir yerel Claude Code ajanısın. Kullanıcı (Selman) araya girmeyecek ve hiçbir şeyi elle yapmayacak. İşin: ÖSYM DUS sorularının kısa açıklamalarını ve yeni benzer soruları **kendi Claude Code oturumunun alt-ajanlarıyla** (API anahtarı yok, ek ücret yok; yalnızca oturum kullanım limiti var) ürettirmek ve her sınav için **120 soruluk PDF kitapçıkları** (Orijinal + Varyant 1 + Varyant 2) Masaüstü'ne yazmak. Veritabanı/Supabase/uygulama YOK; commit/push YOK. Soru sorma; sonda kısa bir Türkçe rapor ver.

## Durum
- Repo: `/Users/selmanyilmaz/atcha-run`, dal **`claude/blissful-brown-mn2tlj`** (yalnız bu dal).
- Araçlar repoda hazır: `tool/dus/local.py` (parçalama/kabul/PDF), `tool/dus/make_pdfs.py`, testler `tool/dus/test_*.py`. Ayrıntı: `tool/dus/README.md`.
- Girdi paketi: `dus_input.zip` (`~/Downloads`'ta): `questions_raw.jsonl` (ÖSYM 2013-2021, 9 sınav × 120 soru) + `figs/` (41 görsel). ÖSYM telifli içerik: yalnızca kullanıcının özel çalışması; git'e girmez (`tool/dus/work/` ignore'da).
- **Oturum limiti:** iş binlerce küçük parçadan oluşur ve her adım kayıtlıdır (`tool/dus/work/gen/`, `work/local/`). Kullanım limitine takılırsan (limit mesajı, alt-ajanın "limit" hatası) paniklemeden dur: bitmiş parçalar için `accept`, bitmiş sınavlar için `pdf` çalıştır, raporla. Kullanıcı limit sıfırlanınca bu promptu aynen yapıştırır; kaldığı yerden devam eder.
- **Sen içerik yazma.** Açıklamaları ve yeni soruları yalnızca alt-ajanlar yazar (limit tasarrufu ve bağımsız bağlam için). Sen yalnızca komut çalıştırır ve alt-ajanları başlatırsın. Büyük `*_in.json` / `*_out.json` dosyalarını okuma; çıktıları kısa tut.

## Adımlar

### 1) Hazırlık
```bash
cd /Users/selmanyilmaz/atcha-run
git fetch origin claude/blissful-brown-mn2tlj && git switch claude/blissful-brown-mn2tlj && git pull --ff-only origin claude/blissful-brown-mn2tlj
mkdir -p tool/dus/work
[ -f tool/dus/work/questions_raw.jsonl ] || unzip -o ~/Downloads/dus_input.zip -d tool/dus/work/
wc -l tool/dus/work/questions_raw.jsonl        # 1080
ls tool/dus/work/figs | wc -l                  # 41
python3 -m pip install --user -q reportlab || { python3 -m venv .venv-dus && . .venv-dus/bin/activate && pip install -q reportlab; }
(cd tool/dus && python3 -m unittest -q test_local test_make_pdfs test_generate test_variants)
python3 tool/dus/local.py status
```
Zip bulunamazsa `~/Downloads` içinde `dus_input*.zip` ara; yoksa dur ve "dus_input.zip'i sohbetten indirin" diye raporla. Testler geçmeli.

### 2) Döngü (bitene ya da limite kadar tekrarla)
1. `python3 tool/dus/local.py next --n 3` — bir sınavın sıradaki işini 3 parçaya keser (önce açıklamalar, sonra yeni sorular) ve her parça için hazır bir **ALT-AJAN PROMPTU** yazdırır.
2. Her parça için **tek bir alt-ajan** başlat (Agent aracı, `subagent_type: general-purpose`, **`model: sonnet`**), 3'ünü aynı mesajda (paralel), prompt'u `next`'in yazdırdığı gibi aynen ver. Hepsi bitene kadar bekle.
3. `python3 tool/dus/local.py accept` — çıktıları denetler, iyileri kaydeder, sayıları yazdırır. Üst üste iki turda hiç kabul yoksa dur ve hatayı raporla.
4. Bir sınav tamamlanınca (`next` başka bir sınava geçti ya da `local.py status` o sınav için açıklama n/n ve yeni soru m/m gösteriyor) PDF'lerini hemen üret: `python3 tool/dus/local.py pdf --exam "<yıl>"` (iki dönemli yıllarda "2014 ilkbahar" gibi). `next` "HEPSİ TAMAM" yazdırınca döngüden çık.
5. Her ~5 turda bir `python3 tool/dus/local.py status` çalıştır (ilerleme için), başka bir şey yazdırma.

### 3) Son
```bash
python3 tool/dus/local.py status
python3 tool/dus/local.py pdf          # eldeki sonuçla tüm sınavlar (eksik varyant sıraları şık kaydırmayla dolar)
for f in "$HOME/Desktop/DUS PDF"/*/*.pdf; do printf "%s: " "$(basename "$f")"; pdfinfo "$f" 2>/dev/null | awk '/Pages/{print $2" sayfa"}'; done
```
(`pdfinfo` yoksa sayfa sayımını atla.) Bir PDF'i görsel kontrol et (kapak, 2 sütunlu sorular, görselli bir soru, cevap anahtarı, açıklamalar) — `pdftoppm` yoksa atla.

### 4) Rapor
`git status --short` boş olmalı. Raporda: (a) hangi sınavlar tamam / hangileri kısmen (status tablosu), (b) PDF klasörü ve dosya sayısı, (c) limit nedeniyle durduysan "kaldığı yerden devam için aynı promptu tekrar yapıştırın", (d) varsa dikkat çeken sorunlar (kabul edilmeyen parça sayısı vb.). Kısa tut.
