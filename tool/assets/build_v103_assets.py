#!/usr/bin/env python3
"""Add the approved 1.0.3 masters to the existing Atcha runtime library.

Only resize/encode opaque full-bleed derivatives. Masters are never written,
recropped, keyed or feathered. Extends the existing size registry and folders.
"""
from pathlib import Path
import hashlib
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/generated/atcha_1_0_3'
rows = []
for family, source_folder, stems, width in [
    ('ideas', 'date_ideas', ['date_evde', 'date_disarida', 'date_yemek', 'date_kultur_sanat',
      'date_doga', 'date_romantik', 'date_ucretsiz_basit', 'date_uzak_mesafe'], 1440),
    ('guides', 'guides', ['guide_sohbet', 'guide_aksam_ritueli',
      'guide_hayaller_gelecek', 'guide_onarim'], 1440),
]:
    for stem in stems:
        for master_theme, runtime_theme in [('bordo', 'red'), ('gunes', 'sun')]:
            src = SOURCE / source_folder / f'{stem}_{master_theme}.png'
            digest = hashlib.sha256(src.read_bytes()).hexdigest()
            im = Image.open(src).convert('RGB')
            assert im.size == ((2048, 2048) if family == 'ideas' else (2520, 1680))
            out = ROOT / 'assets/atcha' / family / f'{stem}_{runtime_theme}.webp'
            out.parent.mkdir(parents=True, exist_ok=True)
            h = round(width * im.height / im.width)
            im.resize((width, h), Image.Resampling.LANCZOS).save(out, quality=92, method=6)
            assert hashlib.sha256(src.read_bytes()).hexdigest() == digest
            rows.append(dict(source=str(src.relative_to(ROOT)), source_sha256=digest,
                output=str(out.relative_to(ROOT)), size=[width, h],
                sha256=hashlib.sha256(out.read_bytes()).hexdigest()))
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
s = registry.read_text()
for r in rows:
    entry = f"  '{r['output']}': ({r['size'][0]}, {r['size'][1]}),\n"
    import re
    s = re.sub(r"  '" + re.escape(r['output']) + r"': \([^\n]+\n", '', s)
    s = s.replace('\n};', '\n' + entry + '};')
registry.write_text(s)
(ROOT / 'tool/assets/v103_asset_manifest.json').write_text(json.dumps(rows, indent=2)+'\n')
print(f'Built {len(rows)} runtime images; all masters unchanged.')

# Extend the existing single semantic spec and build manifest.
spec_path = ROOT / 'tool/assets/asset_spec.json'
spec = json.loads(spec_path.read_text())
manifest_path = ROOT / 'tool/assets/final_asset_manifest.json'
manifest = json.loads(manifest_path.read_text())
spec['entries'] = [e for e in spec['entries'] if e['id'] <= 56]
manifest['entries'] = [e for e in manifest['entries'] if e['id'] <= 56]
for idx, r in enumerate(rows, 57):
    stem = Path(r['output']).stem
    key, theme = stem.rsplit('_', 1)
    entry = dict(id=idx, twin=idx+1 if idx % 2 else idx-1, key=key, theme=theme,
        category=Path(r['output']).parent.name, name=key,
        purpose='Approved Atcha HS 1.0.3 content artwork.',
        integration_targets=['Date Ideas' if key.startswith('date_') else 'Guides'],
        requirements='Full frame, no crop or visual modification.', output=r['output'])
    spec['entries'].append(entry)
    out = ROOT / r['output']
    manifest['entries'].append({**entry,
        'source': {'file': Path(r['source']).name, 'path': r['source'], 'sha256': r['source_sha256']},
        'selection': {'file': Path(r['source']).name, 'reason': 'Approved final pack', 'mode': 'C'},
        'output_info': {'width': r['size'][0], 'height': r['size'][1], 'bytes': out.stat().st_size,
            'sha256': r['sha256']}})
manifest['total'] = manifest['selected'] = len(manifest['entries'])
spec_path.write_text(json.dumps(spec, ensure_ascii=False, indent=1)+'\n')
manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=1)+'\n')
