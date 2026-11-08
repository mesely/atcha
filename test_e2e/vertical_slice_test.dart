// Scenarios A + B: the whole vertical slice against the real local stack.
//
// User A goes through the UI like a person would (welcome → email code from
// the mail catcher → onboarding → invite → Today → answer). User B is a
// second real account driven through the API as the partner: joins with
// the code A's screen shows, answers, and reads A's reaction. Run with:
//
//   tool/local_stack/start.sh && flutter test test_e2e
@Tags(['e2e'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

void main() {
  testWidgets('A: email code → onboarding → invite → answer; '
      'B: joins → answers → reveal → reaction → history', (tester) async {
    final env = StackEnv.tryLoad()!;
    final d = Driver(tester, env);
    await d.boot();
    final email = uniqueEmail('ayse');
    Partner? b;

    try {
      await d.launch();

      // ── A: sign up with the emailed code ──────────────────────────────
      await signInWithEmailUi(d, email, shotPrefix: 'a');
      await d.screenshot('a04_name');

      // ── A: onboarding ─────────────────────────────────────────────────
      await d.type('Ayşe');
      await d.tapText('Devam et');
      await d.untilText('Ne zamandır birliktesiniz?');
      await d.screenshot('a05_date');
      await d.tapText('Tarihi sonra eklerim');

      await d.untilText('Eşinizi davet edin');
      String? code;
      await d.until(
        () => (code = inviteCodeOnScreen(d)) != null,
        reason: 'invite code on the connect step',
      );
      await d.screenshot('a06_invite');
      // The code on screen is the one the server holds for A.
      final session =
          (await d.api(() => d.client.rpc<Object?>('get_session_state')))!
              as Map;
      expect((session['pending_invite']! as Map)['code'], code);
      expect(session['display_name'], 'Ayşe');

      await d.tapText('Önce tek başıma bakayım');

      // ── A: Today, state 0 (no partner yet) ────────────────────────────
      await d.untilLocation('/today');
      await d.untilText('Cevapla');
      final item = await todayItem(d);
      final itemId = item['id']! as String;
      final prompt = promptOf(item);
      await d.untilText(prompt);
      expect(d.showsText('Partnerin katılınca birlikte açacaksınız'), isTrue);
      expect(d.showsText('Partnerini davet et'), isTrue);
      d.expectCleanFrame();
      await d.screenshot('a07_today_solo');

      // ── A: answers the daily question ─────────────────────────────────
      await d.tapText('Cevapla');
      await d.untilText(prompt);
      await d.screenshot('a08_compose_empty');
      final myQuote = await answerInUi(
        d,
        item,
        'Pazar sabahı birlikte uzun bir kahvaltı.',
        submit: false,
      );
      await d.screenshot('a09_compose_filled');
      await d.tapText('Mühürle ve gönder');
      await d.untilText(
        'Cevabın saklandı. Partnerin katılınca birlikte açacaksınız.',
      );
      await d.until(
        () => d.network.sent.contains('/rest/v1/rpc/submit_answer'),
        reason: 'submit_answer reached the server',
      );
      await d.settle(rounds: 10);
      expect(d.showsText(myQuote), isTrue);
      await d.screenshot('a10_locked_solo');

      final admin = Admin(env);
      final aId = d.client.auth.currentUser!.id;
      final aRows = await d.api(() => admin.answers(itemId: itemId));
      expect(aRows, hasLength(1), reason: 'exactly one answer row for A');
      expect(aRows.single['user_id'], aId);

      await d.tapText('Tamam');
      await d.untilLocation('/today');
      // Today's own sealed line (the answer screen's sentence is still in the
      // tree while its route pops), then let the transition finish.
      await d.untilText('Mühürlü; partnerin katılınca birlikte açacaksınız');
      await d.settle(rounds: 10);

      // ── B joins with the code from A's screen ─────────────────────────
      b = await d.api(() => Partner.create(env, 'Burak'));
      final partner = b!;
      final joined = await d.api(() => partner.acceptInvite(code!));
      expect(joined['restored'], isFalse);

      // Security: before B answers, B reads no answer of A's.
      final bToday = await d.api(partner.today);
      final bItem = (bToday['item']! as Map).cast<String, Object?>();
      expect(bItem['id'], itemId, reason: 'A and B share the daily item');
      expect(bItem['partner_answered'], isTrue);
      expect(bItem['my_answered'], isFalse);
      final bSees = await d.api(() => partner.visibleAnswers(itemId));
      expect(bSees, isEmpty, reason: 'RLS hides A\'s answer from B');

      // ── A pulls to refresh → "Bağlandınız" → Today state 2 ────────────
      await pullToRefresh(d);
      await d.untilText('Bağlandınız.');
      await d.settle(rounds: 30);
      await d.screenshot('a11_connected');
      // The pair mark carries the names for screen readers (initials on
      // screen).
      expect(find.bySemanticsLabel(RegExp('Ayşe ve Burak')), findsWidgets);
      d.expectCleanFrame();
      await d.tapText('Devam et');
      await d.untilLocation('/today');
      await d.untilText('Burak cevaplayınca ikisi birlikte açılır');
      await d.screenshot('a12_today_waiting_for_b');

      // ── B answers (via the API) ───────────────────────────────────────
      const bText = 'Deniz kenarında sessiz bir yürüyüş.';
      await d.api(() => partner.answer(bItem, bText));
      final bQuote = bItem['format'] == 'text'
          ? bText
          : (((bItem['options'] as List?)?.first as Map?)?['label']
                        as Map?)?['tr']
                    as String? ??
                '';
      // B now sees exactly two rows: the reveal rule opened both.
      final bAfter = await d.api(() => partner.visibleAnswers(itemId));
      expect(bAfter.map((r) => r['user_id']).toSet(), {aId, partner.id});

      // ── A: resume → state 4 (both answered) → reveal ──────────────────
      await d.backgroundAndResume();
      await d.untilText('Cevapları aç');
      expect(d.showsText('İkiniz de cevapladınız. Birlikte açmaya ne dersiniz?'), isTrue);
      if (bItem['format'] == 'text') {
        expect(
          d.showsText(bText),
          isFalse,
          reason: 'B\'s answer must not show before A opens it',
        );
      }
      await d.screenshot('a13_today_reveal_ready');

      await d.tapText('Cevapları aç');
      await d.untilLocation('/answer/$itemId');
      await d.until(
        () => d.showsText(bQuote) && d.showsText(myQuote),
        reason: 'both answers on the reveal',
      );
      await d.settle(rounds: 30);
      d.expectCleanFrame();
      await d.screenshot('a14_revealed');

      // ── A reacts; B reads it ──────────────────────────────────────────
      await d.tapText('Sevdim');
      await d.until(
        () => d.network.sent.contains('/rest/v1/rpc/react'),
        reason: 'react RPC sent',
      );
      await d.settle(rounds: 10);
      await d.screenshot('a15_reacted');
      final reactions = await d.api(() => partner.visibleReactions(itemId));
      expect(reactions, hasLength(1));
      expect(reactions.single['user_id'], aId);
      expect(reactions.single['kind'], 'heart');

      // ── Us tab: the answer is in the history ──────────────────────────
      await d.tapLabel('Kapat');
      await d.untilLocation('/today');
      await d.settle(rounds: 10);
      await d.screenshot('a16_today_done');
      await d.tapText('Biz');
      await d.untilLocation('/us');
      await d.untilText('Ayşe & Burak');
      await d.settle(rounds: 10);
      d.expectCleanFrame();
      await d.screenshot('a17_us_top');
      // The couple's first revealed answer is the "İlk cevabınız"
      // milestone, which quotes the prompt and stands in for that day's
      // timeline entry (timeline_rows.dart dedupes the two).
      await d.scrollUntil(find.text('“$prompt”'));
      expect(d.showsText('CEVABINIZ'), isTrue);
      d.expectCleanFrame();
      await d.screenshot('a18_us_history');

      await disposeClient(tester, admin.client);
    } finally {
      await d.dispose();
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);
}
