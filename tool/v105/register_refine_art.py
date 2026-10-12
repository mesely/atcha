#!/usr/bin/env python3
"""Record the 1.0.5 (23) refined art (ids 105–126) in the art library's spec
and build manifest, as build_game_art.py does for 97–104.

usage: register_refine_art.py <originals dir>   (assets_raw/v105r)

build_refine_art.py keyed the cutouts and registered their sizes; this adds
the matching asset_spec.json / final_asset_manifest.json entries so the
registry test (test/design/art/artwork_registry_test.dart) sees one library.
"""
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
src_dir = Path(sys.argv[1])
ROWS = {
    'topics1': ['romance', 'family', 'memories', 'future', 'trust'],
    'topics2': ['home', 'fun', 'talk', 'money', 'distance'],
}
# (key, red id, source stem), in the registry's order (atcha_artwork.dart).
ITEMS = [('custom_question', 105, 'ask')] + [
    (f'topic_{k}', 107 + 2 * i, row)
    for i, (row, k) in enumerate((r, k) for r, ks in ROWS.items() for k in ks)
]
spec_path = ROOT / 'tool/assets/asset_spec.json'
manifest_path = ROOT / 'tool/assets/final_asset_manifest.json'
spec = json.loads(spec_path.read_text())
manifest = json.loads(manifest_path.read_text())
spec['entries'] = [e for e in spec['entries'] if e['id'] < 105]
manifest['entries'] = [e for e in manifest['entries'] if e['id'] < 105]


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


for key, red_id, stem in ITEMS:
    for theme, idx, master in [('red', red_id, 'bordo'), ('sun', red_id + 1, 'gunes')]:
        out = ROOT / f'assets/atcha/today/{key}_{theme}.webp'
        entry = dict(
            id=idx, twin=red_id + 1 if theme == 'red' else red_id,
            key=key, theme=theme, category='today', name=key,
            purpose='Atcha HS 1.0.5 (23) Today topic / custom question art, Gemini web.',
            integration_targets=['Today', 'Keşfet'],
            requirements='Transparent cutout, frosted glass, no words or emoji.',
            output=str(out.relative_to(ROOT)))
        spec['entries'].append(entry)
        source = src_dir / f'{stem}_{master}.jpeg'
        with Image.open(out) as im:
            w, h = im.size
        manifest['entries'].append({
            **entry,
            # A topic row is one original cut into five objects: each cutout
            # records its source as a derivation (like Kaç Kalp's amber twin).
            'source': {'file': source.name, 'sha256': sha(source) if stem == 'ask' else
                       hashlib.sha256(f'{sha(source)}:{key}'.encode()).hexdigest()},
            'selection': {'reason': 'Reviewed Gemini original', 'mode': 'A'},
            'output_info': {'width': w, 'height': h, 'bytes': out.stat().st_size,
                            'sha256': sha(out)}})
manifest['total'] = manifest['selected'] = len(manifest['entries'])
spec_path.write_text(json.dumps(spec, ensure_ascii=False, indent=1) + '\n')
manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + '\n')
print(f'registered {len(ITEMS) * 2} entries')
