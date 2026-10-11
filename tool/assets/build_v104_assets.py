#!/usr/bin/env python3
"""Encode the 16 visually reviewed Gemini originals as runtime derivatives.

PNG masters and downloaded originals remain unchanged. Existing ids 1–80,
including the approved 1.0.3 journey covers, are preserved byte-for-byte.
"""
from pathlib import Path
import hashlib
import json
import re
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/generated/atcha_1_0_4'
rows = []
for family, source_folder, stems in [
    ('topics', 'topics', ['topic_gunluk', 'topic_para', 'topic_aile']),
    ('ideas', 'date_ideas', ['date_oyun', 'date_muzik', 'date_uretmek', 'date_kitap', 'date_dinlenmek']),
]:
    for stem in stems:
        for master_theme, runtime_theme in [('bordo', 'red'), ('gunes', 'sun')]:
            src = SOURCE / source_folder / f'{stem}_{master_theme}.png'
            digest = hashlib.sha256(src.read_bytes()).hexdigest()
            original = SOURCE / '.originals' / f'{stem}_{master_theme}.jpeg'
            im = Image.open(src).convert('RGB')
            assert im.size == (2048, 2048), (src, im.size)
            out = ROOT / 'assets/atcha' / family / f'{stem}_{runtime_theme}.webp'
            out.parent.mkdir(parents=True, exist_ok=True)
            im.resize((1440, 1440), Image.Resampling.LANCZOS).save(out, quality=92, method=6)
            assert hashlib.sha256(src.read_bytes()).hexdigest() == digest
            rows.append(dict(source=str(src.relative_to(ROOT)), source_sha256=digest,
                original=str(original.relative_to(ROOT)), original_sha256=hashlib.sha256(original.read_bytes()).hexdigest(),
                output=str(out.relative_to(ROOT)), size=[1440, 1440], sha256=hashlib.sha256(out.read_bytes()).hexdigest()))
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
s = registry.read_text()
for r in rows:
    entry = f"  '{r['output']}': (1440, 1440),\n"
    s = re.sub(r"  '" + re.escape(r['output']) + r"': \([^\n]+\n", '', s)
    s = s.replace('\n};', '\n' + entry + '};')
registry.write_text(s)
(ROOT / 'tool/assets/v104_asset_manifest.json').write_text(json.dumps(rows, indent=2)+'\n')
spec_path = ROOT / 'tool/assets/asset_spec.json'
manifest_path = ROOT / 'tool/assets/final_asset_manifest.json'
spec = json.loads(spec_path.read_text()); manifest = json.loads(manifest_path.read_text())
spec['entries'] = [e for e in spec['entries'] if e['id'] < 81]
manifest['entries'] = [e for e in manifest['entries'] if e['id'] < 81]
for idx, r in enumerate(rows, 81):
    key, theme = Path(r['output']).stem.rsplit('_', 1)
    entry = dict(id=idx, twin=idx+1 if idx%2 else idx-1, key=key, theme=theme,
        category=Path(r['output']).parent.name, name=key,
        purpose='Atcha HS 1.0.4 semantic topic/date artwork generated through Gemini web.',
        integration_targets=['Topics' if key.startswith('topic_') else 'Date Ideas'],
        requirements='Full frame, paired composition, no words or decorative emoji.', output=r['output'])
    spec['entries'].append(entry)
    out = ROOT / r['output']
    manifest['entries'].append({**entry,
        'source': {'file': Path(r['source']).name, 'path': r['source'], 'sha256':r['source_sha256']},
        'selection': {'file': Path(r['source']).name, 'reason':'Reviewed Gemini original, correct semantic motif', 'mode':'C'},
        'output_info': {'width':1440,'height':1440,'bytes':out.stat().st_size,'sha256':r['sha256']}})
manifest['total'] = manifest['selected'] = len(manifest['entries'])
spec_path.write_text(json.dumps(spec, ensure_ascii=False, indent=1)+'\n')
manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=1)+'\n')
print(f'Built {len(rows)} runtime images; original downloads and PNG masters unchanged.')
