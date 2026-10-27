#!/usr/bin/env python3
"""Downloads the PDFs listed in a sources file into a folder that is NOT in the repository.

  python3 tool/dus/fetch_osym.py sources.json ~/dus_pdfs

sources.json: [{"kind":"osym_full","year":2017,"session":null,"title":"…","url":"https://dokuman.osym.gov.tr/…pdf"}]
The files are the owner's own copies for private study: they stay out of git (the folder is
outside the repository) and are never uploaded anywhere. Only osym.gov.tr hosts are accepted,
every file must be a real PDF, and each download is logged with its sha256.
"""
import hashlib
import json
import sys
import urllib.parse
import urllib.request
from pathlib import Path

ALLOWED = ("osym.gov.tr",)


def main(sources, out_dir):
    out = Path(out_dir).expanduser()
    out.mkdir(parents=True, exist_ok=True)
    log = []
    for s in json.loads(Path(sources).read_text(encoding="utf-8")):
        host = urllib.parse.urlparse(s["url"]).hostname or ""
        if not any(host == h or host.endswith("." + h) for h in ALLOWED):
            print(f"skip (host not allowed): {s['url']}")
            continue
        name = f"{s['year']}_{s.get('session') or 'tek'}_{s['kind']}.pdf"
        req = urllib.request.Request(s["url"], headers={"User-Agent": "atcha-dus-study/1.0 (private study copy)"})
        data = urllib.request.urlopen(req, timeout=60).read()
        if not data.startswith(b"%PDF"):
            print(f"not a PDF: {s['url']}")
            continue
        (out / name).write_bytes(data)
        log.append({**s, "file": name, "sha256": hashlib.sha256(data).hexdigest(), "bytes": len(data)})
        print(f"ok {name} {len(data)} bytes")
    (out / "downloads.json").write_text(json.dumps(log, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
