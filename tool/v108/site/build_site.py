#!/usr/bin/env python3
"""Builds the static legal site into site/ (privacy, terms, delete-account in
seven languages, assetlinks.json). Publish the folder as-is (GitHub Pages,
Cloudflare Pages, Netlify…). Set the contact email and the site URL in
tool/v108/site/config.json first; --publish refuses placeholders.

usage: build_site.py [--publish]"""
import html, json, pathlib, sys, importlib.util, datetime

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / 'site'
cfg = json.loads((HERE / 'config.json').read_text())
if '--publish' in sys.argv and ('REPLACE' in cfg['contact_email'] or 'REPLACE' in cfg['base_url']):
    sys.exit('Set contact_email and base_url in tool/v108/site/config.json first.')

def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / f'{name}.py')
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m.T
A, B = load('texts_en_tr'), load('texts_other')
LANGS = [('tr', 'Türkçe'), ('en', 'English'), ('es', 'Español'), ('pt-BR', 'Português'), ('de', 'Deutsch'), ('fr', 'Français'), ('uk', 'Українська')]
PAGES = {'privacy': 'Privacy · Gizlilik', 'terms': 'Terms · Koşullar', 'delete': 'Delete account · Hesabı sil'}
NAV = {'tr': ('Gizlilik', 'Koşullar', 'Hesabı sil'), 'en': ('Privacy', 'Terms', 'Delete account'), 'es': ('Privacidad', 'Condiciones', 'Eliminar cuenta'),
       'pt-BR': ('Privacidade', 'Termos', 'Excluir conta'), 'de': ('Datenschutz', 'Nutzung', 'Konto löschen'), 'fr': ('Confidentialité', 'Conditions', 'Supprimer le compte'), 'uk': ('Конфіденційність', 'Умови', 'Видалити акаунт')}
date = cfg.get('date') or datetime.date.today().isoformat()
contact = cfg['contact_email']

CSS = """:root{--bg:#faecde;--ink:#3b1a14;--soft:#7a4b3f;--rose:#a8381f;--card:#fff8f0}
@media(prefers-color-scheme:dark){:root{--bg:#3a1222;--ink:#fbe9e1;--soft:#d9b3b4;--rose:#f0a1a8;--card:#4a1a2d}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.6 -apple-system,BlinkMacSystemFont,'Inter','Segoe UI',Roboto,sans-serif}
main{max-width:720px;margin:0 auto;padding:24px 20px 64px}h1{font-size:28px;line-height:1.2;margin:.2em 0 .1em}h2{font-size:18px;margin:1.6em 0 .3em;color:var(--rose)}
p{margin:.5em 0}.meta{color:var(--soft);font-size:14px}nav,.langs{display:flex;flex-wrap:wrap;gap:8px 16px;margin:12px 0}a{color:var(--rose)}
.langs a{padding:4px 10px;border:1px solid var(--soft);border-radius:999px;text-decoration:none;color:var(--ink);font-size:14px}.langs a[aria-current]{background:var(--rose);color:var(--bg);border-color:var(--rose)}
footer{margin-top:48px;color:var(--soft);font-size:13px}"""

def page(kind, lang):
    texts = {**{k: dict(v) for k, v in A.items()}}
    src = A[kind].get(lang) or B[kind][lang]
    title, sub, sections = src
    nav = ''.join(f'<a href="../{k}/{lang}.html">{html.escape(n)}</a>' for k, n in zip(('privacy', 'terms', 'delete'), NAV[lang]))
    langs = ''.join(f'<a href="{l}.html"' + (' aria-current="page"' if l == lang else '') + f' hreflang="{l}">{n}</a>' for l, n in LANGS)
    body = ''.join(f'<h2>{html.escape(h)}</h2>' + ''.join('<p>' + html.escape(p.replace('{CONTACT}', contact)) .replace(html.escape(contact), f'<a href="mailto:{contact}">{html.escape(contact)}</a>') + '</p>' for p in ps) for h, ps in sections)
    return f"""<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)} · Atcha HS</title><meta name="robots" content="index,follow"><style>{CSS}</style></head><body><main>
<nav aria-label="Atcha HS">{nav}</nav><div class="langs" role="navigation" aria-label="Language">{langs}</div>
<h1>{html.escape(title)}</h1><p class="meta">{html.escape(sub.replace('{DATE}', date))}</p>{body}
<footer>Atcha HS · {html.escape(contact)}</footer></main></body></html>"""

OUT.mkdir(exist_ok=True)
for kind in PAGES:
    for lang, _ in LANGS:
        d = OUT / kind; d.mkdir(exist_ok=True)
        (d / f'{lang}.html').write_text(page(kind, lang))
    # /privacy → picks the visitor's language
    (OUT / f'{kind}.html').write_text(f"""<!doctype html><meta charset="utf-8"><title>Atcha HS</title><script>
var L=['tr','en','es','pt-BR','de','fr','uk'],n=(navigator.language||'en'),p=L.indexOf(n)>=0?n:(L.indexOf(n.split('-')[0])>=0?n.split('-')[0]:(n.toLowerCase().indexOf('pt')==0?'pt-BR':'en'));
location.replace('{kind}/'+p+'.html');</script><noscript><a href="{kind}/en.html">English</a> · <a href="{kind}/tr.html">Türkçe</a></noscript>""")
(OUT / 'index.html').write_text("<!doctype html><meta charset=\"utf-8\"><title>Atcha HS</title><p><a href=\"privacy.html\">Privacy</a> · <a href=\"terms.html\">Terms</a> · <a href=\"delete.html\">Delete account</a></p>")
wk = OUT / '.well-known'; wk.mkdir(exist_ok=True)
(wk / 'assetlinks.json').write_text(json.dumps([{'relation': ['delegate_permission/common.handle_all_urls'],
    'target': {'namespace': 'android_app', 'package_name': 'app.atcha.atcha',
               'sha256_cert_fingerprints': [cfg['release_sha256']] + list(cfg.get('extra_sha256', []))}}], indent=2) + '\n')
(OUT / '.nojekyll').write_text('')
print('site built:', sum(1 for _ in OUT.rglob('*.html')), 'pages')
