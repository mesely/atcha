// Atcha HS 1.0.3: "Bu, ilişkinizi nasıl güçlendirir?" — the research behind
// each question set. Coverage, uniqueness, resolution and access.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  test('every real pack and daily construct has a source; no two share one', () async {
    expect(
      await Db.scalar(
        "select count(*) from content_packs p where p.is_active and p.id not like 't\\_%' "
        "and not exists (select 1 from content_set_evidence m where m.set_type = 'pack' and m.set_id = p.id)",
      ),
      0,
    );
    expect(
      await Db.scalar(
        'select count(distinct q.construct) from questions q where q.is_active and q.game_type_id is null '
        'and q.daily_rank is not null and q.construct is not null and not exists (select 1 from content_set_evidence m '
        "where m.set_type = 'daily_construct' and m.set_id = q.construct)",
      ),
      0,
    );
    for (final type in ['pack', 'daily_construct']) {
      expect(
        await Db.scalar(
          'select count(*) - count(distinct evidence_id) from content_set_evidence where set_type = @t',
          {'t': type},
        ),
        0,
        reason: '$type sets must not share an article',
      );
    }
    // Plain words only: no statistics or percentages in what the sheet says.
    expect(
      await Db.scalar(
        "select count(*) from content_set_evidence m join evidence_sources s on s.id = m.evidence_id "
        "where (m.applies::text || s.shows::text || s.limits::text) ~ '[0-9%]'",
      ),
      0,
    );
    expect(await Db.scalar('select count(*) from evidence_sources where doi is null'), 0);
  });

  test('a daily item resolves its construct, a round item its pack; others are refused', () async {
    final c = await linkedCouple('Evidence');
    final other = await linkedCouple('EvidenceOther');
    final today = await c.a.today();
    final daily = today['item'] as Map;
    // The harness plays with fixture packs; point the item at a real question.
    await Db.sql(
      "update activity_items set question_id = (select id from questions where is_active and game_type_id is null "
      "and daily_rank is not null and construct = 'curiosity' order by id limit 1) where id = @i::uuid",
      {'i': daily['id']},
    );
    final e = await c.a.rpc('set_evidence', {'p_item': daily['id']}) as Map?;
    final construct = await Db.scalar(
      'select q.construct from activity_items i join questions q on q.id = i.question_id where i.id = @i::uuid',
      {'i': daily['id']},
    );
    expect(e, isNotNull);
    expect(e!['set_type'], construct == null ? 'pack' : 'daily_construct');
    expect((e['source'] as Map)['citation'], isNotEmpty);
    expect((e['source'] as Map)['url'], startsWith('https://'));
    expect((e['applies'] as Map)['tr'], isNotEmpty);
    expect(((e['source'] as Map)['limits'] as Map)['tr'], isNotEmpty);

    final all = await c.a.rpc('get_today_all', {'p_timezone': tz}) as Map;
    final quiz = (all['rounds'] as Map)['quiz'] as Map;
    final session = await c.a.rpc('get_session', {'p_activity': quiz['activity_id']}) as Map;
    final item = (session['items'] as List).first as Map;
    await Db.sql(
      "update activity_items set question_id = (select id from questions where is_active and pack_id = 'iyi_haber' "
      "and game_type_id is not null order by id limit 1) where id = @i::uuid",
      {'i': item['id']},
    );
    final r = await c.b.rpc('set_evidence', {'p_item': item['id']}) as Map;
    expect(r['set_type'], 'pack');
    expect(r['set_id'], 'iyi_haber');

    await expectCode(other.a.rpc('set_evidence', {'p_item': daily['id']}), 'not_found');
    expectRefused(await anonRpc('set_evidence', {'p_item': daily['id']}));
    final g = await c.a.rpc('evidence_for_set', {'p_type': 'pack', 'p_id': 'iyi_haber'}) as Map;
    expect((g['source'] as Map)['doi'], '10.1037/0022-3514.87.2.228');
    await expectCode(c.a.rpc('evidence_for_set', {'p_type': 'x', 'p_id': 'y'}), 'invalid_request');
  });
}
