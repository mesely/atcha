// Atcha HS 1.0.3: saved date ideas as customizable shared plans, the plan
// reminder, and the couple pulse (the one realtime signal).
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<String> freeIdea() async =>
      await Db.scalar(
            "select id from date_ideas where is_active and not is_premium order by sort_order limit 1",
          )
          as String;

  Future<Map> plan(
    TestUser u,
    String idea, {
    String? venue,
    String? when,
    String? date,
    String? photo,
    bool remind = true,
  }) async =>
      await u.rpc('save_date_plan', {
            'p_idea': idea,
            'p_venue': venue,
            'p_when': when,
            'p_date': date,
            'p_photo_path': photo,
            'p_remind': remind,
          })
          as Map;

  String day(DateTime d) => d.toIso8601String().substring(0, 10);

  test('a plan is optional, shared, and replaced as a whole', () async {
    final c = await linkedCouple('PlanA');
    final idea = await freeIdea();
    await c.a.rpc('set_date_idea_saved', {'p_idea': idea, 'p_saved': true});
    final rows = await c.b.select(
      'saved_date_ideas?select=idea_id,venue,plan_when&idea_id=eq.$idea',
    );
    expect(rows.single['venue'], isNull, reason: 'saving stays a plain save');

    final p = await plan(
      c.a,
      idea,
      venue: '  Moda   sahili ',
      when: 'this_weekend',
    );
    expect(p['venue'], 'Moda sahili', reason: 'whitespace folded');
    expect(p['when'], 'this_weekend');
    expect(
      p['date'],
      isNull,
      reason: 'a broad choice is never a fake exact date',
    );
    expect(p['window_start'], isNotNull);
    expect(DateTime.parse(p['window_end'] as String).weekday, DateTime.sunday);

    // The partner sees and edits the same plan; omitted fields clear.
    final seen = await c.b.select(
      'saved_date_ideas?select=plan_id,venue,plan_when&idea_id=eq.$idea',
    );
    expect(seen.single['plan_id'], p['plan_id']);
    final tomorrow = day(DateTime.now().add(const Duration(days: 2)));
    final q = await plan(c.b, idea, when: 'date', date: tomorrow);
    expect(q['venue'], isNull);
    expect(q['date'], tomorrow);
    expect(q['window_start'], isNull);
    expect(q['updated_by_me'], true);
  });

  test(
    'refusals: past dates, bad venue, foreign photo paths, other couples',
    () async {
      final c = await linkedCouple('PlanB');
      final other = await linkedCouple('PlanBo');
      final idea = await freeIdea();
      final yesterday = day(DateTime.now().subtract(const Duration(days: 2)));
      await expectCode(
        plan(c.a, idea, when: 'date', date: yesterday),
        'invalid_date',
      );
      await expectCode(plan(c.a, idea, when: 'date'), 'invalid_date');
      await expectCode(plan(c.a, idea, when: 'someday'), 'invalid_request');
      await expectCode(plan(c.a, idea, venue: '<script>'), 'invalid_request');
      await expectCode(plan(c.a, idea, venue: 'x' * 81), 'invalid_request');
      final p = await plan(c.a, idea);
      await expectCode(
        plan(c.a, idea, photo: '${other.id}/${p['plan_id']}/abcdefgh.jpg'),
        'invalid_request',
      );
      await expectCode(
        plan(c.a, idea, photo: '${c.id}/${uuid()}/abcdefgh.jpg'),
        'invalid_request',
      );
      await expectCode(
        plan(c.a, idea, photo: '${c.id}/${p['plan_id']}/../x.jpg'),
        'invalid_request',
      );
      // The other couple cannot read it.
      expect(
        await other.a.select(
          'saved_date_ideas?select=idea_id&couple_id=eq.${c.id}',
        ),
        isEmpty,
      );
    },
  );

  test(
    'photos: write only into your own plan; replaced photos go to the janitor',
    () async {
      final c = await linkedCouple('PlanC');
      final idea = await freeIdea();
      final p = await plan(c.a, idea);
      final path = '${c.id}/${p['plan_id']}/abcdefgh12.jpg';
      final write = await asUser(
        c.b.id,
        (db) async => (await db.execute(
          "select public.can_access_media_path('$path', true)",
        )).first.first,
      );
      expect(write, true);
      final foreign = await linkedCouple('PlanCo');
      final denied = await asUser(
        foreign.a.id,
        (db) async => (await db.execute(
          "select public.can_access_media_path('$path', false)",
        )).first.first,
      );
      expect(denied, false);

      await plan(c.a, idea, photo: path);
      final second = '${c.id}/${p['plan_id']}/ijklmnop34.jpg';
      await plan(c.a, idea, photo: second);
      expect(
        await Db.scalar(
          'select count(*) from media_deletion_queue where storage_path = @p',
          {'p': path},
        ),
        1,
      );
      await c.a.rpc('set_date_idea_saved', {'p_idea': idea, 'p_saved': false});
      expect(
        await Db.scalar(
          'select count(*) from media_deletion_queue where storage_path = @p',
          {'p': second},
        ),
        1,
      );
    },
  );

  test(
    'reminder: exact date tomorrow → one per partner; moved or forgotten → none',
    () async {
      final c = await linkedCouple('PlanD');
      final idea = await freeIdea();
      // Fix the couple's clock: its local "now" is 10:xx in a known zone.
      final tz =
          await Db.scalar(
                "select name from pg_timezone_names where extract(hour from now() at time zone name) = 10 "
                "and name like 'Etc/%' limit 1",
              )
              as String?;
      if (tz == null)
        return; // no zone at 10:00 right now (never on a real clock)
      await Db.sql('update couples set timezone = @t where id = @c', {
        't': tz,
        'c': c.id,
      });
      final local = DateTime.parse(
        await Db.scalar("select (now() at time zone @t)::date::text", {'t': tz})
            as String,
      );
      final p = await plan(
        c.a,
        idea,
        when: 'date',
        date: day(local.add(const Duration(days: 1))),
      );
      await Db.scalar('select public.enqueue_scheduled_notifications()');
      await Db.scalar('select public.enqueue_scheduled_notifications()');
      final sent = await Db.sql(
        "select user_id from notification_outbox where kind = 'date_plan_reminder' and ref_id = @p",
        {'p': p['plan_id']},
      );
      expect(sent.length, 2, reason: 'both partners, deduplicated across runs');

      await plan(c.a, idea, when: 'this_week');
      expect(
        await Db.scalar(
          "select count(*) from notification_outbox where kind = 'date_plan_reminder' and ref_id = @p and sent_at is null",
          {'p': p['plan_id']},
        ),
        0,
        reason: 'a changed plan cancels its pending reminder',
      );
    },
  );

  test('pulse: a topic per change, readable by members only', () async {
    final c = await linkedCouple('Pulse');
    final idea = await freeIdea();
    Future<int> version(String topic) async =>
        (await Db.scalar(
              'select coalesce(max(version), 0) from couple_pulse where couple_id = @c and topic = @t',
              {'c': c.id, 't': topic},
            )
            as int);
    final before = await version('plans');
    await plan(c.a, idea, venue: 'Ev');
    expect(await version('plans'), greaterThan(before));

    final today = await c.a.today();
    await c.a.submit(
      (today['item'] as Map)['id'] as String,
      answerFor(today['item'] as Map),
    );
    expect(await version('today'), greaterThan(0));

    await grantPremium(c.b);
    expect(await version('access'), greaterThan(0));

    final rows = await c.b.select('couple_pulse?select=topic,version');
    expect(
      rows.map((r) => r['topic']),
      containsAll(['plans', 'today', 'access']),
    );
    final outsider = await newUser('PulseX');
    expect(
      await outsider.select('couple_pulse?select=topic&couple_id=eq.${c.id}'),
      isEmpty,
    );
    final insert = await c.a.rest(
      'POST',
      'couple_pulse',
      body: {'couple_id': c.id, 'topic': 'plans'},
    );
    expect(insert.ok, false);
  });
}
