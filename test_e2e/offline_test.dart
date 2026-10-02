// Scenario C: answering without a network, against the real backend.
//
// The device loses its connection between opening the question and tapping
// "Gönder". The answer must stay on the device with an honest status, reach
// the server once the connection is back (or after a restart), and land
// exactly once.
@Tags(['e2e'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

void main() {
  testWidgets('C: answer sent offline waits on the device, then lands '
      'exactly once when the network returns', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    try {
      final aId = await signUpAndOnboardApi(d, 'Cem');
      b = await linkPartnerApi(d, 'Deniz');
      final partner = b;
      // Deniz answers first: Cem's Today is in state 3.
      final bItem = (await d.api(partner.today))['item']! as Map;
      const bText = 'Kahve, kitap ve yağmur sesi.';
      await d.api(() => partner.answer(bItem.cast(), bText));
      final itemId = bItem['id']! as String;

      await d.launch();
      await landOnToday(d);
      await d.untilText(
        'Deniz cevapladı. Seninki de gelince ikisi birlikte açılır.',
      );
      expect(d.showsText(bText), isFalse);
      d.expectCleanFrame();
      await d.screenshot('c01_today_partner_answered');

      // Open the question online, lose the network, then send.
      final item = await todayItem(d);
      await d.tapText('Cevapla');
      final mine = await answerInUi(
        d,
        item,
        'Akşam yürüyüşü, telefon evde.',
        submit: false,
      );
      await d.goOffline();
      await d.tapText('Mühürle ve gönder');
      await d.untilText('Çevrimdışı, cevabın cihazında saklı');
      expect(d.showsText(mine), isTrue, reason: 'the answer stays on screen');
      expect(d.showsText(bText), isFalse);
      expect(d.network.refused, greaterThan(0));
      d.expectCleanFrame();
      await d.screenshot('c02_locked_waiting_offline');

      expect(
        await d.api(() => admin.answers(itemId: itemId, userId: aId)),
        isEmpty,
        reason: 'nothing reached the server while offline',
      );

      await d.tapText('Tamam');
      await d.untilLocation('/today');
      await d.settle(rounds: 10);
      expect(
        d.showsText(
          'Çevrimdışısın. Cevapların saklanıyor, bağlantı gelince '
          'gönderilecek.',
        ),
        isTrue,
      );
      expect(d.showsText(bText), isFalse);
      d.expectCleanFrame();
      await d.screenshot('c03_today_offline_pending');

      // The connection comes back: the outbox flushes on its own.
      await d.goOnline();
      await d.until(
        () => submitsSent(d) >= 1,
        reason: 'outbox flushed submit_answer after reconnecting',
      );
      await d.untilText('Cevapları aç');
      final rows = await d.api(
        () => admin.answers(itemId: itemId, userId: aId),
      );
      expect(rows, hasLength(1));
      expect(submitsSent(d), 1, reason: 'sent exactly once');
      await d.screenshot('c04_today_back_online');

      // The reveal shows both, now that both are on the server.
      await d.tapText('Cevapları aç');
      await d.until(
        () => d.showsText(bText) && d.showsText(mine),
        reason: 'both answers revealed',
      );
      await d.settle(rounds: 20);
      d.expectCleanFrame();
      await d.screenshot('c05_revealed_after_offline');
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);

  testWidgets('C: a queued answer survives the app being killed and is '
      'delivered on the next launch', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    try {
      final aId = await signUpAndOnboardApi(d, 'Ece');
      b = await linkPartnerApi(d, 'Fırat');
      await d.launch();
      await landOnToday(d);
      await d.untilText('Cevapla');
      final item = await todayItem(d);
      final itemId = item['id']! as String;

      await d.tapText('Cevapla');
      final mine = await answerInUi(
        d,
        item,
        'Birlikte yemek yapmak.',
        submit: false,
      );
      await d.goOffline();
      await d.tapText('Mühürle ve gönder');
      await d.untilText('Çevrimdışı, cevabın cihazında saklı');

      // Killed while offline, opened again later with a connection.
      await d.relaunch();
      await d.untilLocation('/today');
      await d.until(
        () => submitsSent(d) >= 1,
        reason: 'queued answer flushed after relaunch',
      );
      await d.untilText(
        'Cevabın hazır. Fırat cevaplayınca ikisi birlikte açılacak.',
      );
      expect(d.showsText(mine), isTrue);
      final rows = await d.api(
        () => admin.answers(itemId: itemId, userId: aId),
      );
      expect(rows, hasLength(1));
      expect(submitsSent(d), 1);
      d.expectCleanFrame();
      await d.screenshot('c06_today_after_restart');
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);
}
