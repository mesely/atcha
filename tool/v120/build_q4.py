#!/usr/bin/env python3
"""ATCHA 1.2 "Neşter IV": Haftanın Quizi sets, Bugün's one-question journey steps and the time-capsule topics,
from the content written under tool/v120/q4/BRIEF.md minus everything the independent 8-persona jury did not
pass (every criterion's panel mean >= 90 and no persona below 80; build_n3.passes).

Inputs
  tool/v120/q4/quiz/<qz_slug>.txt    # qz_<slug> size=16|32 / title: / subtitle: / - option ...
  tool/v120/q4/bits/<pack>.txt       # gb_<slug> pack= guide= construct= / title: / lead: / tr: / together:
  tool/v120/q4/capsule.txt           - <title> // <prompt>
  tool/v120/q4/scores/quiz_<qz_slug>.tsv, bits_<pack>.tsv, capsule.tsv   (later *_add*.tsv override)

usage
  build_q4.py [--check]              validate; print what passes
  build_q4.py --out <migration.sql>  also write the migration and lib/features/capsule/capsule_topics.dart
"""
import csv, re, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_bar as B  # noqa: E402
from build_n3 import passes  # noqa: E402

ROOT = B.ROOT
Q4 = ROOT / 'tool/v120/q4'
DART = ROOT / 'lib/features/capsule/capsule_topics.dart'
# Bugün's 16 topics (ensure_daily_topic / today_packs).
TODAY_PACKS = {'anilar', 'derin', 'eglenceli', 'iletisim', 'iyi_haber', 'romantik', 'sosyal_hayat', 'takdir_minnet',
               'gelecek', 'yanimda', 'uzak_mesafe', 'flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece'}
CATEGORY = {'takdir_minnet': 'appreciation', 'iletisim': 'communication', 'yanimda': 'trust'}
# "Together" when the writer left none: the answers are open, one small shared thing.
# Neşter IV round 3: the thread of each journey step (tool/v120/q4/threads/<topic>.tsv)
THREADS = {}
for _p in sorted((Q4 / 'threads').glob('*.tsv')) if (Q4 / 'threads').exists() else []:
    for _r in csv.reader(open(_p), delimiter='\t'):
        if len(_r) >= 2 and _r[0].startswith('gb_') and re.match(r'^[a-z0-9_]{2,40}$', _r[1].strip()):
            THREADS[_r[0].strip()] = _r[1].strip()
TOGETHER_DEFAULT = 'Cevaplar açılınca birbirinize birer "neden?" sormak ister misiniz?'


def scores(name):
    out = {}
    # the first pass, then every later round (_add*, _f*, _g*, ...), a later file overriding an earlier one
    paths = [Q4 / 'scores' / f'{name}.tsv'] + sorted((Q4 / 'scores').glob(f'{name}_*.tsv'))
    for path in paths:
        if not path.exists():
            continue
        with open(path) as f:
            for row in csv.reader(f, delimiter='\t'):
                if not row or row[0] in ('id', '') or row[0].startswith('#'):
                    continue
                try:
                    d, m, b, k, g, mn = (int(float(x)) for x in row[1:7])
                    ok = row[7].strip() in ('1', 'yes', 'true')
                except (ValueError, IndexError):
                    continue
                out[row[0].strip()] = {'D': d, 'M': m, 'B': b, 'K': k, 'G': g, 'min': mn, 'pass': ok}
    return out


def total(s):
    return s['D'] + s['M'] + s['B'] + s['K'] + s['G'] + s['min']


def text_problems(where, text, *, question=False):
    probs = []
    low = text.lower()
    for b in B.BANNED:
        if b.lower() in low:
            probs.append(f'{where}: banned "{b}"')
    if 'tahmin' in low:
        probs.append(f'{where}: speaks of guessing (retired in 1.1)')
    if B.PARTNER_ANY.search(text):
        probs.append(f'{where}: "partner" (journey steps and quiz are read by both)')
    if '{' in text or '  ' in text or text != text.strip():
        probs.append(f'{where}: spacing or placeholder')
    if B.ASCII_FALLBACK.search(low):
        probs.append(f'{where}: ASCII Turkish ({B.ASCII_FALLBACK.search(low).group(0)})')
    if B.WRONG_I.search(text):
        probs.append(f'{where}: I for İ')
    if question and B.IMPERATIVE_END.search(text):
        probs.append(f'{where}: ends in a command')
    return probs


def parse_blocks(path):
    blocks, cur = [], None
    for raw in path.read_text().splitlines():
        line = raw.rstrip()
        if line.startswith('# '):
            head = line[2:].split()
            cur = {'id': head[0], 'meta': dict(x.split('=', 1) for x in head[1:] if '=' in x), 'items': [],
                   'src': path.name}
            blocks.append(cur)
        elif cur is None or not line or line.startswith('//'):
            continue
        elif line.startswith('- '):
            cur['items'].append(line[2:].strip())
        elif ':' in line:
            k, v = line.split(':', 1)
            cur[k.strip()] = v.strip()
    return blocks


def quiz_sets(probs):
    out = []
    for path in sorted((Q4 / 'quiz').glob('qz_*.txt')):
        for q in parse_blocks(path):
            sid = q['id']
            sc = scores(f'quiz_{path.stem}')
            if not re.match(r'^qz_[a-z0-9_]{2,40}$', sid):
                probs.append(f'{sid}: bad id')
                continue
            for k in ('title', 'subtitle'):
                if not q.get(k):
                    probs.append(f'{sid}: no {k}')
                probs += text_problems(f'{sid} {k}', q.get(k, ''))
            if not passes(sc.get(sid)):
                print(f'  quiz {sid}: the set itself did not pass', file=sys.stderr)
                continue
            # The jury deleted every failing option line (scores/quiz_<slug>.tsv numbers the candidates it saw,
            # refills as #n<k>), so what is left in the file is the bracket, in the writer's order.
            size = int(q['meta'].get('size', '0'))
            labels = q['items']
            for n, label in enumerate(labels, 1):
                probs += text_problems(f'{sid}#{n}', label)
                if len(label) > 28:
                    probs.append(f'{sid}#{n}: option over 28 characters')
                if label.endswith('⁺'):
                    probs.append(f'{sid}#{n}: still marked new (the jury has not finished)')
            if len({x.lower() for x in labels}) != len(labels):
                probs.append(f'{sid}: duplicate options')
            if size not in (16, 32) or len(labels) != size:
                probs.append(f'{sid}: {len(labels)} options for size={size}')
                continue
            if sum(1 for k, v in sc.items() if k.startswith(sid + '#') and passes(v)) < size:
                probs.append(f'{sid}: fewer passing rows in the jury file than options')
                continue
            items = [{'id': f'o{n}', 'label': {'tr': label}} for n, label in enumerate(labels, 1)]
            out.append({'id': sid, 'title': q['title'], 'subtitle': q['subtitle'], 'items': items})
    return out


def bits(probs):
    out = []
    for path in sorted((Q4 / 'bits').glob('*.txt')):
        pack = path.stem
        sc = scores(f'bits_{pack}')
        for b in parse_blocks(path):
            i, m = b['id'], b['meta']
            where = f'{i} [{b["src"]}]'
            p = []
            if not re.match(r'^gb_[a-z0-9_]{2,57}$', i):
                p.append(f'{where}: bad id')
            if m.get('pack') != pack or pack not in TODAY_PACKS:
                p.append(f'{where}: pack {m.get("pack")} in {pack}.txt')
            if m.get('construct') not in B.CONSTRUCTS:
                p.append(f'{where}: construct {m.get("construct")}')
            for k in ('title', 'lead', 'tr'):
                if not b.get(k):
                    p.append(f'{where}: no {k}')
            prompt = b.get('tr', '')
            if prompt and (len(prompt) > 130 or not prompt.endswith('?')):
                p.append(f'{where}: the question is <= 130 characters and ends with "?"')
            if len(b.get('title', '')) > 40:
                p.append(f'{where}: title over 40 characters')
            for k in ('title', 'lead', 'together'):
                p += text_problems(f'{where} {k}', b.get(k, ''))
            p += text_problems(f'{where} tr', prompt, question=True)
            if not passes(sc.get(i)):
                continue
            probs += p
            if not p:
                out.append({'id': i, 'pack': pack, 'parent': None if m.get('guide') in (None, 'none') else m['guide'],
                            'title': b['title'], 'lead': b['lead'], 'prompt': prompt,
                            'together': b.get('together') or TOGETHER_DEFAULT, 's': sc[i], 'thread': m.get('thread') or THREADS.get(i)})
    return out


def capsule(probs):
    sc = scores('capsule')
    out = []
    lines = [x[2:].strip() for x in (Q4 / 'capsule.txt').read_text().splitlines() if x.startswith('- ')]
    # The jury deleted failing lines (its ids are the candidates' line numbers), so every line left passed.
    for path in sorted((Q4 / 'scores').glob('capsule_r*.tsv')):
        sc.update({f'{path.stem}:{k}': v for k, v in scores(path.stem).items()})
    if sum(1 for v in sc.values() if passes(v)) < len(lines):
        probs.append('capsule: more lines than the jury passed')
    for n, line in enumerate(lines, 1):
        if '//' not in line:
            probs.append(f'capsule {n}: no "//"')
            continue
        title, prompt = (x.strip() for x in line.split('//', 1))
        stage = None
        m = re.match(r'^\[(long_distance|discovering|established|committed|lives_apart)\]\s*(.+)$', title)
        if m:
            stage, title = m.group(1), m.group(2).strip()
        p = text_problems(f'capsule {n}', title) + text_problems(f'capsule {n}', prompt, question=True)
        if len(title) > 32:
            p.append(f'capsule {n}: title over 32 characters')
        probs += p
        if not p:
            out.append((title, prompt, stage))
    return out


def L(tr):
    # Turkish-only UI; guides keep an `en` key (guide_steps_valid), the same text.
    return {'tr': tr, 'en': tr}


def build_sql(sets, bs):
    out = ['-- ATCHA 1.2 Neşter IV content (tool/v120/build_q4.py; do not edit by hand).',
           f'-- {len(sets)} quiz sets, {len(bs)} journey steps; every line passed the 8-persona jury.', '']
    out.append('update public.quiz_sets set is_active = false;')
    vals = [f'  ({B.s_(s["id"])}, {B.lit({"tr": s["title"]})}, {B.lit({"tr": s["subtitle"]})}, {B.lit(s["items"])}, '
            f'{n}, true)' for n, s in enumerate(sets, 1)]
    if vals:
        out.append('insert into public.quiz_sets (id, title, subtitle, items, sort_order, is_active) values\n'
                   + ',\n'.join(vals) + '\non conflict (id) do update set title = excluded.title, '
                   'subtitle = excluded.subtitle, items = excluded.items, sort_order = excluded.sort_order, '
                   'is_active = true;')
    out.append('')
    out.append('update public.guides set is_active = false where is_bit;')
    rows = []
    for n, b in enumerate(bs, 1):
        tier, tone = B.PACKS[b['pack']]
        steps = [{'kind': 'read', 'body': L(b['lead'])},
                 {'kind': 'answer', 'format': 'text', 'prompt': L(b['prompt'])},
                 {'kind': 'together', 'body': L(b['together'])}]
        rows.append('  (' + ', '.join([B.s_(b['id']), B.s_(b['pack']), B.s_(CATEGORY.get(b['pack'], 'conversation')),
                                       B.lit(L(b['title'])), B.lit(L(b['lead'])), B.lit(L(b['lead'])),
                                       B.s_(tone), B.lit(steps), B.s_(b['parent']), str(n), B.s_(b['thread'])]) + ')')
    if rows:
        out.append(
            'insert into public.guides (id, pack_id, category, title, subtitle, intro, minutes, tone, is_premium, art,\n'
            '  sort_order, is_active, steps, is_bit, parent_guide, thread)\n'
            'select v.id, v.pack, v.cat::public.guide_category, v.title, v.sub, v.intro, 3, v.tone::public.tone, false,\n'
            "  coalesce(p.art, 'sparkles'), v.ord, true, v.steps, true, p.id, v.thread\n"
            'from (values\n' + ',\n'.join(rows) + '\n) v(id, pack, cat, title, sub, intro, tone, steps, parent, ord, thread)\n'
            'left join public.guides p on p.id = v.parent and not p.is_bit\n'
            'on conflict (id) do update set pack_id = excluded.pack_id, category = excluded.category,\n'
            '  title = excluded.title, subtitle = excluded.subtitle, intro = excluded.intro, tone = excluded.tone,\n'
            '  art = excluded.art, sort_order = excluded.sort_order, is_active = true, steps = excluded.steps,\n'
            '  is_bit = true, parent_guide = excluded.parent_guide, thread = excluded.thread;')
    return '\n'.join(out) + '\n'


def dart_str(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


def build_dart(topics):
    # universal topics first, then the stage ones
    topics = sorted(topics, key=lambda x: x[2] is not None)
    body = ''.join(f'  (\n    {dart_str(t)},\n    {dart_str(p)},\n  ),\n' for t, p, _ in topics)
    stages = ''.join(f"  {'null' if st is None else dart_str(st)},\n" for _, _, st in topics)
    return f'''/// Zaman kapsülü konuları (Neşter IV): what to write about, each with one
/// sentence that makes you want to start. Every line passed the 8-persona
/// jury (tool/v120/q4/scores/capsule.tsv); the writer can always choose their
/// own topic instead.
///
/// Generated from tool/v120/q4/capsule.txt by tool/v120/build_q4.py.
const capsuleTopicsTr = <(String, String)>[
{body}];

/// The relationship stage a topic is written for (`couple_context` stages:
/// long_distance, discovering, established, committed); null for everyone.
const capsuleTopicStage = <String?>[
{stages}];

/// The topics a couple is offered: everyone's, and those of their stages.
List<int> capsuleTopicsFor(Iterable<String> stages) => [
  for (var i = 0; i < capsuleTopicsTr.length; i++)
    if (capsuleTopicStage[i] == null || stages.contains(capsuleTopicStage[i])) i,
];

/// The topic suggested for a moment: the same within a day, another the
/// next day (no randomness in a widget's build); a stage topic every other day.
int capsuleTopicFor(
  DateTime day, {{
  int offset = 0,
  Iterable<String> stages = const [],
}}) {{
  final n = day.difference(DateTime(2026)).inDays + offset;
  final mine = capsuleTopicsFor(stages);
  final staged = [for (final i in mine) if (capsuleTopicStage[i] != null) i];
  if (staged.isNotEmpty && n.isEven) return staged[(n ~/ 2) % staged.length];
  return mine[n % mine.length];
}}
'''


def main():
    args = sys.argv[1:]
    probs = []
    sets, bs, caps = quiz_sets(probs), bits(probs), capsule(probs)
    from collections import Counter
    print(f'quiz sets: {len(sets)} ({", ".join(f"{s["id"]}:{len(s["items"])}" for s in sets)})')
    print(f'journey steps: {len(bs)} {dict(sorted(Counter(b["pack"] for b in bs).items()))}')
    print(f'capsule topics: {len(caps)}')
    if probs:
        print('\n'.join(probs), file=sys.stderr)
        sys.exit(1)
    if '--out' in args:
        if len(caps) < 8:
            sys.exit('fewer than 8 capsule topics passed')
        Path(args[args.index('--out') + 1]).write_text(build_sql(sets, bs))
        DART.write_text(build_dart(caps))
        print('wrote', args[args.index('--out') + 1], 'and', DART.relative_to(ROOT))


if __name__ == '__main__':
    main()
