// Content integrity after the Turkish copy pass (20261008000600_turkish_copy.sql):
// every active question still reads in Turkish, options keep ids and labels,
// this-or-that prompts no longer use the "A / B?" calque, and answered items
// keep the wording that was snapshotted when they were picked.
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  test('every active question has Turkish text and well-formed options', () async {
    final bad = await Db.sql('''
select q.id from public.questions q
where q.is_active and (
  coalesce(btrim(q.prompt->>'tr'), '') = ''
  or (q.options is not null and (
    jsonb_typeof(q.options) <> 'array'
    or exists (select 1 from jsonb_array_elements(q.options) o
               where coalesce(o->>'id', '') = '' or coalesce(btrim(o->'label'->>'tr'), '') = '')
    or (select count(distinct o->>'id') from jsonb_array_elements(q.options) o)
       <> jsonb_array_length(q.options))))''');
    expect([for (final r in bad) r[0]], isEmpty);
  });

  test('this-or-that prompts ask "A mı, B mi?", not "A / B?"', () async {
    final slashed = await Db.sql('''
select q.id from public.questions q
where q.is_active and q.game_type_id = 'this_or_that' and q.prompt->>'tr' like '% / %?' ''');
    expect([for (final r in slashed) r[0]], isEmpty);
  });

  test('a rewritten option keeps its meaning in both languages', () async {
    final row = await Db.sql(
        "select options->0->'label'->>'tr', options->0->'label'->>'en' from public.questions where id = 'pr_eglenceli_12'");
    if (row.isEmpty) return; // ATCHA_SKIP_SEED: no content seed.
    expect(row.single.toList(), ['Kedilerle', 'A rule about cats']);
  });

  test('the seed carries every Turkish copy edit, so a seed run cannot revert production', () async {
    // seed.sql upserts every question; the 20261008000600 edits must live in
    // it too (tool/content/sync_seed_from_edits.py).
    final file = File('../docs/release-1.0.2/evidence/turkish-copy-edits.json');
    final edits = (jsonDecode(await file.readAsString()) as List).cast<Map<String, dynamic>>();
    expect(edits, hasLength(137));
    final any = await Db.scalar("select count(*) from public.questions where id = 'pr_eglenceli_12'");
    if (any == 0) return; // ATCHA_SKIP_SEED: no content seed.
    final drift = <String>[];
    for (final e in edits) {
      final id = e['id'] as String;
      if (id == 'd_235') continue; // Re-edited by 20261009000100 (tiny-challenge marker).
      final row = await Db.sql(
          "select prompt->>'tr', options from public.questions where id = @id", {'id': id});
      final prompt = row.single[0] as String;
      final options = row.single[1] as List?;
      if (e['prompt_tr'] case {'after': final String after} when prompt != after) drift.add('$id prompt');
      for (final o in (e['options_tr'] as List? ?? const []).cast<Map>()) {
        final opt = options!.cast<Map>().singleWhere((x) => x['id'] == o['option_id']);
        if ((opt['label'] as Map)['tr'] != o['after']) drift.add('$id ${o['option_id']}');
      }
    }
    expect(drift, isEmpty);
    expect(
      await Db.scalar("select prompt->>'tr' from public.questions where id = 'd_235'"),
      contains('Sonra yaz:'),
      reason: 'the tiny-challenge card splits its prompt at this marker',
    );
  });

  test('an answered item keeps the wording it was picked with', () async {
    final c = await linkedCouple('CopySnapshot');
    final today = await c.a.today();
    final item = (today['item'] as Map?) ?? today;
    final itemId = item['id'] as String;
    await c.a.submit(itemId, answerFor(item));
    final before = await Db.scalar(
        "select prompt->>'tr' from activity_items where id = @i::uuid", {'i': itemId});
    final question = await Db.scalar(
        'select question_id from activity_items where id = @i::uuid', {'i': itemId});
    final live = await Db.scalar("select prompt from questions where id = @q", {'q': question});
    try {
      await Db.sql(
          "update questions set prompt = jsonb_set(prompt, '{tr}', to_jsonb('Yeni ifade'::text)) where id = @q",
          {'q': question});
      expect(
        await Db.scalar("select prompt->>'tr' from activity_items where id = @i::uuid", {'i': itemId}),
        before,
        reason: 'history shows the snapshot, not the live wording',
      );
    } finally {
      await Db.sql('update questions set prompt = @p::jsonb where id = @q', {'p': live, 'q': question});
    }
  });
}
