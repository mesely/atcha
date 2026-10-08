"""Applies Turkish-only content edits to supabase/seed.sql.

Production content changes ship as forward migrations (e.g.
20261008000600_turkish_copy.sql), but seed.sql stays the source of truth and
upserts every row, so the same edits must live in the seed or a later seed run
would revert them. This script rewrites only the "tr" strings named in an
edits file; ids, option ids/order, English and every other column stay.

Usage: python3 tool/content/sync_seed_from_edits.py <edits.json> [--check]

edits.json is the release evidence format:
  [{"id": ..., "prompt_tr": {"before", "after"}?,
    "options_tr": [{"option_id", "before", "after"}]?}, ...]
--check only reports rows whose seed text differs from "after".
"""
import json
import sys

SEED = 'supabase/seed.sql'


def jsonb_literals(line):
    """(start, end, value) of every '...'::jsonb literal on the line."""
    out, i = [], 0
    while True:
        i = line.find("'", i)
        if i < 0:
            return out
        j, buf = i + 1, []
        while j < len(line):
            if line[j] == "'":
                if line[j + 1:j + 2] == "'":
                    buf.append("'")
                    j += 2
                    continue
                break
            buf.append(line[j])
            j += 1
        end = j + 1
        if line[end:end + 7] == '::jsonb':
            out.append((i, end + 7, json.loads(''.join(buf))))
            i = end + 7
        else:
            i = end


def literal(value):
    return "'" + json.dumps(value, ensure_ascii=False).replace("'", "''") + "'::jsonb"


def main():
    edits = json.load(open(sys.argv[1]))
    check = '--check' in sys.argv
    lines = open(SEED).read().split('\n')
    # A row starts at "  ('<id>'" and may continue on lines indented deeper.
    index = {}
    for n, line in enumerate(lines):
        if line.startswith("  ('"):
            qid = line[4:line.index("'", 4)]
            end = n + 1
            while end < len(lines) and lines[end].startswith('   '):
                end += 1
            index.setdefault(qid, []).append((n, end))
    changed, mismatches = 0, []
    for e in edits:
        rows = index.get(e['id'])
        if not rows or len(rows) != 1:
            raise SystemExit(f"{e['id']}: expected exactly one seed row, found {rows}")
        n, end = rows[0]
        line = '\n'.join(lines[n:end])
        lits = jsonb_literals(line)
        prompt = lits[0][2]
        options = lits[1][2] if len(lits) > 1 and isinstance(lits[1][2], list) else None
        new_prompt, new_options = json.loads(json.dumps(prompt)), json.loads(json.dumps(options))
        if 'prompt_tr' in e:
            if prompt.get('tr') != e['prompt_tr']['after']:
                mismatches.append((e['id'], 'prompt'))
            new_prompt['tr'] = e['prompt_tr']['after']
        for o in e.get('options_tr', []):
            match = [x for x in new_options if x['id'] == o['option_id']]
            if len(match) != 1:
                raise SystemExit(f"{e['id']}: option {o['option_id']} not found")
            if match[0]['label'].get('tr') != o['after']:
                mismatches.append((e['id'], o['option_id']))
            match[0]['label']['tr'] = o['after']
        if check:
            continue
        pieces, last = [], 0
        for k, (a, b, value) in enumerate(lits):
            pieces.append(line[last:a])
            if k == 0:
                pieces.append(literal(new_prompt))
            elif k == 1 and options is not None:
                pieces.append(literal(new_options))
            else:
                pieces.append(line[a:b])
            last = b
        pieces.append(line[last:])
        new_line = ''.join(pieces)
        if new_line != line:
            # Only literals change, never line breaks, so the index stays valid.
            lines[n:end] = new_line.split('\n')
            changed += 1
    if check:
        print(json.dumps({'rows': len(edits), 'differs_from_after': len(mismatches)}))
        sys.exit(1 if mismatches else 0)
    open(SEED, 'w').write('\n'.join(lines))
    print(json.dumps({'rows': len(edits), 'lines_changed': changed}))


if __name__ == '__main__':
    main()
