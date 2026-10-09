// Reminder policy (20261009000300_notification_policy.sql): one reminder at
// the user's hour, an evening one only after a morning/noon hour, never more
// than two a day, none once the partner has answered, none for a solo space;
// message bursts bundle per five minutes; a tap on a push is recorded.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  /// A fixed-offset zone where it is [hour] o'clock right now.
  Future<String> zoneAt(int hour) async {
    for (var off = -12; off <= 14; off++) {
      // POSIX sign: Etc/GMT-3 is UTC+3.
      final tz = off == 0 ? 'Etc/GMT' : (off > 0 ? 'Etc/GMT-$off' : 'Etc/GMT+${-off}');
      final h = await Db.scalar('select extract(hour from now() at time zone @tz)::int', {'tz': tz});
      if (h == hour) return tz;
    }
    throw StateError('no zone at $hour');
  }

  Future<void> putCoupleAt(Couple c, int hour) async =>
      Db.sql('update couples set timezone = @tz where id = @c::uuid', {'tz': await zoneAt(hour), 'c': c.id});

  Future<void> setReminderHour(TestUser u, int hour) => Db.sql(
        'insert into notification_prefs (user_id, reminder_hour) values (@u::uuid, @h) '
        'on conflict (user_id) do update set reminder_hour = excluded.reminder_hour',
        {'u': u.id, 'h': hour},
      );

  Future<void> runScheduler() => Db.sql('select public.enqueue_scheduled_notifications()');

  Future<List<String>> reminders(TestUser u) async {
    final rows = await Db.sql(
      "select dedupe_key from notification_outbox where user_id = @u::uuid "
      "and kind in ('gentle_reminder','daily_urgent','daily_ready') and delivery_status = 'queued' order by id",
      {'u': u.id},
    );
    return [for (final r in rows) r[0] as String];
  }

  /// Today's daily item exists for the couple at its (possibly new) local day.
  Future<Map> todayItem(Couple c) async => (await c.a.today())['item'] as Map;

  test('one reminder at the chosen hour, idempotent, none at other hours', () async {
    final c = await linkedCouple('RemMain');
    await putCoupleAt(c, 15);
    await todayItem(c);
    await setReminderHour(c.a, 15);
    await setReminderHour(c.b, 9);
    await runScheduler();
    await runScheduler();
    final a = await reminders(c.a);
    expect(a, hasLength(1));
    expect(a.single, endsWith(':main'));
    expect(await reminders(c.b), isEmpty, reason: "15:00 is not B's hour");
  });

  test('the default reminder hour is 20:00 and it has no evening follow-up', () async {
    final c = await linkedCouple('RemDefault');
    await putCoupleAt(c, 20);
    await todayItem(c);
    await runScheduler();
    expect(await reminders(c.a), hasLength(1));
    expect(
      await Db.scalar('select reminder_hour from notification_prefs where user_id = @u::uuid', {'u': c.a.id}),
      anyOf(isNull, 20),
    );
  });

  test('a morning hour gets one evening reminder; never more than two a day', () async {
    final c = await linkedCouple('RemEvening');
    await putCoupleAt(c, 9);
    await todayItem(c);
    await setReminderHour(c.a, 9);
    await runScheduler();
    expect(await reminders(c.a), hasLength(1));
    // Evening slot for a 09:00 hour is 20:00.
    await putCoupleAt(c, 20);
    await todayItem(c);
    final day = await Db.scalar('select public.couple_day(@c::uuid)::text', {'c': c.id});
    // Same local day for the cap: move the earlier reminder onto today's key.
    await Db.sql(
      "update notification_outbox set dedupe_key = 'daily-reminder:' || couple_id || ':' || @d || ':main' "
      "where user_id = @u::uuid and kind = 'gentle_reminder'",
      {'u': c.a.id, 'd': day},
    );
    await runScheduler();
    final keys = await reminders(c.a);
    expect(keys.where((k) => k.endsWith(':evening')), hasLength(1));
    // A third habit push is refused by the cap.
    await Db.sql(
      "insert into notification_outbox (user_id, kind, dedupe_key, couple_id) "
      "values (@u::uuid, 'gentle_reminder', 'daily-reminder:' || @c || ':' || @d || ':extra', @c::uuid)",
      {'u': c.a.id, 'c': c.id, 'd': day},
    );
    expect(
      await Db.scalar('select public.habit_pushes_today(@u::uuid, @c::uuid, @d::date)',
          {'u': c.a.id, 'c': c.id, 'd': day}),
      3,
    );
    await Db.sql("delete from notification_outbox where user_id = @u::uuid and kind = 'daily_urgent'", {'u': c.a.id});
    await runScheduler();
    expect((await reminders(c.a)).where((k) => k.endsWith(':evening')), isEmpty,
        reason: 'two habit pushes already exist today');
  });

  test('no reminder once the partner has answered, nor after answering yourself', () async {
    final c = await linkedCouple('RemPartner');
    await putCoupleAt(c, 15);
    final item = await todayItem(c);
    await setReminderHour(c.a, 15);
    await setReminderHour(c.b, 15);
    await c.b.submit(item['id'] as String, answerFor(item));
    await runScheduler();
    expect(await reminders(c.a), isEmpty, reason: 'the partner-answered push replaces it');
    expect(await reminders(c.b), isEmpty, reason: 'B already answered');
  });

  test('a queued reminder gives way when either partner answers', () async {
    final c = await linkedCouple('RemCancel');
    await putCoupleAt(c, 15);
    final item = await todayItem(c);
    await setReminderHour(c.a, 15);
    await runScheduler();
    expect(await reminders(c.a), hasLength(1));
    await c.b.submit(item['id'] as String, answerFor(item));
    expect(await reminders(c.a), isEmpty);
  });

  test('a solo space gets no habit pushes', () async {
    final u = await newUser('RemSolo');
    await u.today();
    final couple = await Db.scalar(
        'select couple_id from couple_members where user_id = @u::uuid and left_at is null', {'u': u.id});
    await Db.sql('update couples set timezone = @tz where id = @c::uuid', {'tz': await zoneAt(20), 'c': couple});
    await u.today();
    await runScheduler();
    expect(await reminders(u), isEmpty);
  });

  test('a burst of messages is one push per five minutes; partner-answered expires in six hours', () async {
    final c = await linkedCouple('RemBundle');
    final item = await todayItem(c);
    await c.a.submit(item['id'] as String, answerFor(item));
    final exp = await Db.scalar(
      "select extract(epoch from expires_at - created_at)::int from notification_outbox "
      "where user_id = @u::uuid and kind = 'partner_answered'",
      {'u': c.b.id},
    );
    expect(exp, inInclusiveRange(6 * 3600 - 60, 6 * 3600 + 60));
    await c.b.submit(item['id'] as String, answerFor(item));
    for (var i = 0; i < 3; i++) {
      await c.a.rpc('send_message', {'p_activity': item['activity_id'], 'p_body': 'Mesaj $i', 'p_client_id': uuid()});
    }
    final pushes = await Db.scalar(
      "select count(*) from notification_outbox where user_id = @u::uuid and kind = 'discussion_message'",
      {'u': c.b.id},
    );
    expect(pushes, lessThanOrEqualTo(2), reason: 'at most a window boundary splits the burst');
  });

  test('only the recipient can mark a push opened', () async {
    final c = await linkedCouple('RemOpened');
    final item = await todayItem(c);
    await c.a.submit(item['id'] as String, answerFor(item));
    final id = await Db.scalar(
      "select id from notification_outbox where user_id = @u::uuid and kind = 'partner_answered'", {'u': c.b.id});
    await c.a.rpc('mark_notification_opened', {'p_id': id});
    expect(await Db.scalar('select opened_at from notification_outbox where id = @i', {'i': id}), isNull);
    await c.b.rpc('mark_notification_opened', {'p_id': id});
    expect(await Db.scalar('select opened_at from notification_outbox where id = @i', {'i': id}), isNotNull);
  });
}
