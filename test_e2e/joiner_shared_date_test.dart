// Scenario J (MVP P0s): the joining partner, through the UI, against the
// real stack.
//
// A (the inviter, driven through the API exactly as A's onboarding calls
// it) picks a historical start date, leaves the date step and creates an
// invite, then waits on the invite screen without finishing onboarding.
// B signs up from the welcome with the emailed code, gives a name, takes
// "Davet kodum var" on the date step,
// lands straight on code entry (no date step), joins with A's code and sees
// A's real day count. Both sessions read the same shared date afterwards,
// also after A finishes, and Today works for both.
@Tags(['e2e'])
library;

import 'package:atcha/features/couple/domain/connected_moment_rule.dart';
import 'package:atcha/features/couple/presentation/widgets/enter_code_panel.dart';
import 'package:atcha/features/couple/presentation/widgets/invite_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

void main() {
  testWidgets('J: "Davet kodum var" → code entry → join keeps the inviter\'s '
      'date for both', (tester) async {
    final env = StackEnv.tryLoad()!;
    final d = Driver(tester, env);
    await d.boot();
    final partners = <Partner>[];
    const start = '2021-06-12';
    try {
      // ── B: welcome → email code ───────────────────────────────────────
      await d.launch();
      await signInWithEmailUi(d, uniqueEmail('berk'), shotPrefix: 'j0');

      // ── A: name, date step left with a date, invite on screen ─────────
      final a = await d.api(() => Partner.create(env, 'Ayla', onboard: false));
      partners.add(a);
      await d.api(() async {
        await a.client
            .from('profiles')
            .update({'display_name': 'Ayla'})
            .eq('id', a.id);
        await a.rpc('save_onboarding_couple', {
          'p_relationship_start': start,
          'p_long_distance': true,
          'p_timezone': 'Europe/Istanbul',
        });
      });
      final code = await d.api(a.createInvite);

      // ── B: name → code entry, never the date step or the share half ───
      await d.type('Berk');
      await d.tapText('Devam et');
      await d.untilText('Ne zamandır birliktesiniz?');
      await d.tapText('Davet kodum var');
      await d.untilText('Eşinizin gönderdiği 8 karakterlik kodu yazın.');
      expect(d.showsText('Ne zamandır birliktesiniz?'), isFalse);
      expect(find.byType(EnterCodePanel), findsOneWidget);
      expect(find.byType(InvitePanel), findsNothing);
      d.expectCleanFrame();
      await d.screenshot('j01_code_entry');

      await d.type(code);
      await d.untilShows('Ayla size bir soru bıraktı.');
      await d.screenshot('j02_preview');
      await d.tapText('Katıl');
      await d.untilText('Bağlandınız.');
      await d.settle(rounds: 30);
      final days = daysTogether(DateTime(2021, 6, 12), DateTime.now());
      final count = NumberFormat.decimalPattern('tr').format(days);
      expect(d.showsText('$count gündür birliktesiniz.'), isTrue);
      d.expectCleanFrame();
      await d.screenshot('j03_connected_shared_date');

      await d.tapText('Devam et');
      await d.untilLocation('/today');
      await d.untilText('Cevapla');
      await d.screenshot('j04_today_b');

      // ── Server: one shared date for both, A finishing changes nothing ─
      Future<Map<String, Object?>> session(
        Future<Object?> Function() read,
      ) async => ((await d.api(read))! as Map).cast<String, Object?>();
      final bSession = await session(
        () => d.client.rpc<Object?>('get_session_state'),
      );
      final aSession = await session(() => a.rpc('get_session_state'));
      for (final s in [aSession, bSession]) {
        final couple = s['couple']! as Map;
        expect(couple['status'], 'active');
        expect(couple['relationship_start'], start);
        expect(couple['long_distance'], isTrue);
      }
      await d.api(
        () => a.rpc('complete_onboarding', {
          'p_display_name': 'Ayla',
          'p_relationship_start': start,
          'p_long_distance': true,
          'p_timezone': 'Europe/Istanbul',
        }),
      );
      final after = await session(
        () => d.client.rpc<Object?>('get_session_state'),
      );
      expect((after['couple']! as Map)['relationship_start'], start);

      // ── Today works for both, on the same daily item ──────────────────
      final bItem = await todayItem(d);
      final aToday = await d.api(a.today);
      expect((aToday['item']! as Map)['id'], bItem['id']);
      expect((aToday['partner']! as Map)['display_name'], 'Berk');
    } finally {
      for (final p in partners) {
        await disposeClient(tester, p.client);
      }
      await d.dispose();
    }
  }, skip: _skip != null);
}
