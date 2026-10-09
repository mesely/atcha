import 'package:test/test.dart';
import 'support/harness.dart';

void main() {
  setUpHarness();
  test(
    'six months retain all daily formats, old/new mix and mild preferences',
    () async {
      final c = await linkedCouple('Selection');
      await c.a.rpc('save_relationship_preferences', {
        'p_stage': 'transition',
        'p_interests': ['onarim_baglanma', 'takdir_minnet', 'iyi_haber'],
      });
      await c.b.rpc('save_relationship_preferences', {
        'p_stage': 'transition',
        'p_interests': ['onarim_baglanma', 'takdir_minnet', 'iyi_haber'],
      });
      // Daily snapshots allocated through the actual picker; no fabricated fixture prompts.
      await Db.sql(
        '''
      do \$\$ declare c uuid := '@COUPLE'::uuid; d date; q text; a uuid; begin
        for n in 0..179 loop
          d:=date '2027-01-01'+n; q:=public.pick_daily_question(c,d);
          if q is null then raise exception 'empty daily selection'; end if;
          insert into activities(couple_id,kind,day) values(c,'daily',d) returning id into a;
          perform public.add_item(a,c,0,q,'match',false);
          perform public.ensure_daily_rounds(c,d);
        end loop;
      end \$\$;
    '''
            .replaceAll('@COUPLE', c.id),
      );
      final rows = (await Db.sql(
        '''select q.id,q.pack_id,coalesce(q.presentation,'question')::text as presentation,a.day from activities a
      join activity_items i on i.activity_id=a.id join questions q on q.id=i.question_id
      where a.couple_id=@c and a.kind='daily' and a.day>=date '2027-01-01' order by a.day''',
        {'c': c.id},
      )).map((r) => r.toColumnMap()).toList();
      expect(rows.length, 180);
      expect(
        rows.map((r) => r['id']).toSet().length,
        180,
        reason: 'Unused content remains ahead of repetition',
      );
      expect(
        rows.map((r) => r['pack_id']).toSet().length,
        greaterThanOrEqualTo(10),
      );
      expect(rows.map((r) => r['presentation']).toSet().length, 7);
      final recent = rows
          .where((r) => (r['id'] as String).startsWith('v103_'))
          .length;
      expect(
        recent,
        lessThanOrEqualTo(26),
        reason: 'Recent packs cannot monopolize daily selection',
      );
      for (var start = 0; start + 7 <= rows.length; start++) {
        expect(
          rows
              .skip(start)
              .take(7)
              .where((r) => (r['id'] as String).startsWith('v103_'))
              .length,
          lessThanOrEqualTo(1),
        );
      }
      final rounds = await Db.sql(
        '''select count(*) as rounds, min(n) as minimum_items from (
      select a.id,count(i.id) n from activities a join activity_items i on i.activity_id=a.id
      where a.couple_id=@c and a.daily_pick_day>=date '2027-01-01' group by a.id) t''',
        {'c': c.id},
      );
      final summary = rounds.single.toColumnMap();
      expect(summary['rounds'], 360);
      expect(summary['minimum_items'], 5);
      print(
        'SELECTOR 180 days: ${rows.map((r) => r['pack_id']).toSet().length} packs, $recent recent questions, 360 full rounds',
      );
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
