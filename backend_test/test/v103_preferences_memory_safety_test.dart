import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();
  test(
    'private canonical preferences combine equally without changing selected day',
    () async {
      final c = await linkedCouple('Prefs');
      await c.a.rpc('save_relationship_preferences', {
        'p_stage': 'established',
        'p_interests': ['takdir_minnet'],
      });
      await c.b.rpc('save_relationship_preferences', {
        'p_stage': 'discovering',
        'p_interests': ['iyi_haber'],
      });
      expect(
        await c.b.client
            .from('relationship_preferences')
            .select()
            .eq('user_id', c.a.id),
        isEmpty,
      );
      final score = await Db.scalar(
        "select preference_affinity(@c, 'takdir_minnet', 'appreciation', date '2026-10-10')",
        {'c': c.id},
      );
      expect(double.parse('$score'), 0.5);
      final neutral = await Db.scalar(
        "select preference_affinity(@c,'takdir_minnet','appreciation',date '2026-10-09')",
        {'c': c.id},
      );
      expect(double.parse('$neutral'), 0);
      await expectCode(
        c.a.rpc('save_relationship_preferences', {
          'p_interests': ['made_up_topic'],
        }),
        'invalid_request',
      );
      await expectCode(
        c.a.rpc('save_relationship_preferences', {
          'p_stage': 'married_is_best',
        }),
        'invalid_request',
      );
      final t = await c.a.today();
      await c.a.rpc('save_relationship_preferences', {
        'p_stage': 'transition',
        'p_interests': [],
      });
      expect((await c.b.today())['item']['id'], t['item']['id']);
    },
  );
  test(
    'resurfacing: leap years, multiple memories, no leak, available free',
    () async {
      expect(
        await Db.scalar(
          "select memory_anniversary(date '2024-02-29',date '2025-02-28')",
        ),
        true,
      );
      expect(
        await Db.scalar(
          "select memory_anniversary(date '2024-02-29',date '2028-02-28')",
        ),
        false,
      );
      expect(
        await Db.scalar(
          "select memory_anniversary(date '2024-02-29',date '2028-02-29')",
        ),
        true,
      );
      expect(
        await Db.scalar(
          "select memory_anniversary(date '2026-10-09',date '2026-10-09')",
        ),
        false,
      );
      final c = await freeCouple('Resurface');
      final outsider = await linkedCouple('ResurfaceOther');
      final day =
          await Db.scalar('select couple_day(@c)::text', {'c': c.id}) as String;
      final d = DateTime.parse(day);
      for (final year in [d.year - 1, d.year - 2]) {
        await c.a.client.from('memories').insert({
          'couple_id': c.id,
          'title': 'Earlier $year',
          'happened_on': '$year-${day.substring(5)}',
          'category': 'other',
        });
      }
      final rows = await c.a.rpc('memory_resurfacing') as List;
      expect(rows.length, greaterThanOrEqualTo(2));
      expect(await c.b.rpc('memory_resurfacing'), rows);
      expect(await outsider.a.rpc('memory_resurfacing'), isEmpty);
    },
  );
  test(
    'reports are private, target-scoped, and emit no partner pulse',
    () async {
      final c = await linkedCouple('Safety');
      final outsider = await linkedCouple('SafetyOther');
      final pulse = await Db.scalar(
        'select sum(version) from couple_pulse where couple_id=@c',
        {'c': c.id},
      );
      final report = await c.a.rpc('submit_safety_report', {
        'p_kind': 'partner',
        'p_reason': 'coercion',
        'p_detail': 'Private detail',
      });
      expect(
        await Db.scalar(
          'select reporter_id::text from safety_reports where id=@r',
          {'r': report},
        ),
        c.a.id,
      );
      expect(
        await Db.scalar(
          'select sum(version) from couple_pulse where couple_id=@c',
          {'c': c.id},
        ),
        pulse,
      );
      await expectLater(
        c.b.client.from('safety_reports').select(),
        throwsA(anything),
      );
      final otherToday = await outsider.a.today();
      await expectCode(
        c.a.rpc('submit_safety_report', {
          'p_kind': 'activity',
          'p_target': otherToday['item']['activity_id'],
          'p_reason': 'other',
        }),
        'not_found',
      );
      await expectCode(
        c.a.rpc('submit_safety_report', {
          'p_kind': 'partner',
          'p_reason': 'invalid',
        }),
        'invalid_request',
      );
    },
  );
  test(
    'adult and Terms acceptance is versioned and required for onboarding',
    () async {
      final u = await newUser('Legal');
      await Db.sql('delete from legal_acceptances where user_id=@u', {
        'u': u.id,
      });
      await expectCode(
        u.rpc('complete_onboarding', {'p_display_name': 'Legal'}),
        'legal_acceptance_required',
      );
      await expectCode(
        u.rpc('accept_legal', {
          'p_adult': false,
          'p_terms_version': '2026-10-09',
          'p_privacy_version': '2026-10-09',
        }),
        'invalid_request',
      );
      await u.rpc('accept_legal', {
        'p_adult': true,
        'p_terms_version': '2026-10-09',
        'p_privacy_version': '2026-10-09',
      });
      await u.rpc('complete_onboarding', {'p_display_name': 'Legal'});
      final other = await newUser('LegalOther');
      expect(
        await other.client
            .from('legal_acceptances')
            .select()
            .eq('user_id', u.id),
        isEmpty,
      );
      expect(
        await Db.scalar(
          'select count(*) from legal_acceptances where user_id=@u',
          {'u': u.id},
        ),
        1,
      );
    },
  );
  test('three small packs and four valid bilingual guides', () async {
    expect(
      await Db.scalar("select count(*) from questions where id like 'v103_%'"),
      36,
    );
    expect(
      await Db.scalar(
        "select count(*) from guides where id like 'g_v103_%' and guide_steps_valid(steps)",
      ),
      4,
    );
    expect(
      await Db.scalar(
        "select count(*) from questions where id like 'v103_%' and risk in ('R0','R1') and tone<>'flirty'",
      ),
      36,
    );
  });
}
