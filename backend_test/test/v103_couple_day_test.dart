// Atcha HS 1.0.3: both partners see the same daily question, quiz and game
// for the same couple-day, whatever timezone each phone is in. The day is
// the couple's (couples.timezone, set once when the space was created),
// decided by the server; a device's zone never moves it.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  const zones = [
    'Europe/Istanbul',
    'Europe/Stockholm',
    'America/New_York',
    'Asia/Tokyo',
  ];

  Future<Map> all(TestUser u, String zone) async =>
      await u.rpc('get_today_all', {'p_timezone': zone}) as Map;

  String sig(Map t) {
    final rounds = t['rounds'] as Map;
    return [
      (t['item'] as Map?)?['id'],
      (rounds['quiz'] as Map?)?['activity_id'],
      (rounds['game'] as Map?)?['activity_id'],
      rounds['day'],
    ].join('|');
  }

  test(
    'every zone, both partners: one assignment, one day, stable on reopen',
    () async {
      final c = await linkedCouple('DayA');
      final tz = await Db.scalar('select timezone from couples where id = @c', {
        'c': c.id,
      });
      final first = sig(await all(c.a, zones.first));
      for (final z in zones) {
        expect(sig(await all(c.a, z)), first, reason: 'A in $z');
        expect(sig(await all(c.b, z)), first, reason: 'B in $z');
      }
      expect(
        await Db.scalar('select timezone from couples where id = @c', {
          'c': c.id,
        }),
        tz,
        reason: "a device's zone never rewrites the couple's",
      );
      final dailies = await Db.scalar(
        "select count(*) from activities where couple_id = @c and kind = 'daily'",
        {'c': c.id},
      );
      expect(dailies, 1, reason: 'reopening never creates a second daily');
    },
  );

  test("the joiner's zone does not move the inviter's couple-day", () async {
    final a = await newUser('DayBA');
    final b = await newUser('DayBB');
    // A creates the space in Tokyo (couple-day = Tokyo); B lives in New York.
    await a.rpc('get_today_all', {'p_timezone': 'Asia/Tokyo'});
    await b.rpc('get_today_all', {'p_timezone': 'America/New_York'});
    final code =
        ((await a.rpc('create_invite')) as List).first['code'] as String;
    final couple = ((await b.rpc('accept_invite', {'p_code': code})) as List)
        .first['couple_id'];
    expect(
      await Db.scalar('select timezone from couples where id = @c', {
        'c': couple,
      }),
      'Asia/Tokyo',
    );
    final ta = await all(a, 'Asia/Tokyo');
    final tb = await all(b, 'America/New_York');
    expect(sig(tb), sig(ta));
    expect(
      (ta['rounds'] as Map)['day'],
      await Db.scalar("select ((now() at time zone 'Asia/Tokyo')::date)::text"),
    );
  });

  test(
    "a turned couple-day brings a new assignment; yesterday's answer stays put",
    () async {
      final c = await linkedCouple('DayC');
      final t1 = await all(c.a, 'Europe/Istanbul');
      final item = t1['item'] as Map;
      await c.a.submit(item['id'] as String, answerFor(item));
      // Turn the day: move today's rows one day back, as the clock would.
      await Db.sql(
        "update activities set day = day - 1 where couple_id = @c and kind = 'daily'",
        {'c': c.id},
      );
      await Db.sql(
        'update activities set daily_pick_day = daily_pick_day - 1 '
        'where couple_id = @c and daily_pick_day is not null',
        {'c': c.id},
      );
      final t2 = await all(c.b, 'Asia/Tokyo');
      expect((t2['item'] as Map)['id'], isNot(item['id']));
      expect(sig(await all(c.a, 'America/New_York')), sig(t2));
      final owner = await Db.scalar(
        'select i.id::text from answers x join activity_items i on i.id = x.item_id where x.user_id = @u',
        {'u': c.a.id},
      );
      expect(owner, item['id'], reason: 'the answer stays with its own day');
    },
  );
}
