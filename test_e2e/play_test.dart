// Phase 4, Oyna against the real backend: a prediction round played in the
// UI, the partner's side sealed until both finished, results as discovery,
// the free daily limit, and another couple locked out of the round.
@Tags(['e2e'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/phase4.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

void main() {
  testWidgets('A plays a prediction round; B stays sealed until both finished; '
      'results open as discoveries; the free limit holds', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    Partner? outsider;
    try {
      final aId = await signUpAndOnboardApi(d, 'Deniz');
      b = await linkPartnerApi(d, 'Ece');
      await d.launch();
      await landOnToday(d);

      // Oyna: the prediction family is the one hero.
      await d.tapText('Oyna');
      await d.untilText('Birlikte oynayın');
      await d.untilText('Beni Ne Kadar Tanıyorsun?');
      await d.screenshot('p4_play_01_tab');
      await d.tapText('Beni Ne Kadar Tanıyorsun?');
      await d.untilText('Karışık başla');
      await d.screenshot('p4_play_02_game');
      await d.tapText('Karışık başla');
      await d.until(
        () => d.location()?.startsWith('/play/session/') ?? false,
        reason: 'the round opens',
      );
      final activityId = d.location()!.split('/').last;
      final items = await roundItems(d, activityId);
      expect(items, hasLength(5));

      for (final (i, item) in items.indexed) {
        if (i == 1) await d.screenshot('p4_play_03_round');
        await answerRoundItemInUi(d, item, index: i, total: items.length);
      }
      await d.untilText('Senin turun tamam.');
      await d.screenshot('p4_play_04_waiting');

      // Server: five answers with guesses, delivered once each.
      await d.untilServer(() async {
        var n = 0;
        for (final item in items) {
          n += (await admin.answers(
            itemId: item['id']! as String,
            userId: aId,
          )).length;
        }
        return n == 5;
      }, reason: "all of A's answers stored");
      final rows = await d.api(
        () => admin.client
            .from('answers')
            .select('prediction')
            .eq('user_id', aId)
            .inFilter('item_id', [for (final i in items) i['id']! as String]),
      );
      expect(rows.every((r) => r['prediction'] != null), isTrue);

      // B sees none of A's answers before playing (RLS), item by item.
      for (final item in items) {
        expect(
          await d.api(() => b!.visibleAnswers(item['id']! as String)),
          isEmpty,
        );
      }
      expect(d.showsText('Ece cevabı'), isFalse);

      // B plays; A's results open, led by what they found out.
      await partnerPlaysRound(d, b, items);
      // The waiting screen follows B live into the reveal deck. Walk it the
      // way a person does: open each card, go on, then to the summary.
      await d.untilText('Kartı aç');
      await d.screenshot('p4_play_04b_deck_sealed');
      for (var i = 0; i < items.length; i++) {
        await d.tapText('Kartı aç');
        await d.settle(rounds: 8);
        if (i == 0) await d.screenshot('p4_play_04c_deck_open');
        await d.tapText(
          i < items.length - 1 ? 'Sonraki kart' : 'Neler keşfettik?',
        );
        await d.settle(rounds: 8);
      }
      await d.untilShows('BU TURDA');
      expect(
        d.showsText('yeni şey öğrendiniz') ||
            d.showsText('Bu tur birbirinizi ezbere bildiniz.') ||
            // Free-text guesses still await verdicts: no claim either way.
            d.showsText('değerlendirilmeyi bekliyor'),
        isTrue,
        reason: d.visibleTexts().join(' | '),
      );
      await d.screenshot('p4_play_05_results');
      for (final item in items) {
        expect(
          await d.api(() => b!.visibleAnswers(item['id']! as String)),
          hasLength(2),
        );
      }

      // Another couple can't open the round or its items.
      outsider = await d.api(() => Partner.create(d.env, 'Zeyno'));
      await d.api(() => outsider!.today());
      final error = await d.api(() async {
        try {
          await outsider!.rpc('get_session', {'p_activity': activityId});
          return 'allowed';
        } on PostgrestException catch (e) {
          return e.message;
        }
      });
      expect(error, 'not_found');
      expect(
        await d.api(
          () => outsider!.visibleAnswers(items.first['id']! as String),
        ),
        isEmpty,
      );

      // Free tier: two rounds a day. B starts the second, A asks for a third.
      await d.api(
        () => b!.rpc('start_game', {
          'p_game_type': 'who_more',
          'p_client_id': uuid(),
        }),
      );
      await d.tapText('Bir tur daha');
      await d.untilText('Karışık başla');
      await d.tapText('Karışık başla');
      await d.untilText(
        'Bugünlük ücretsiz turlar bitti. Yarın yine buradayız.',
      );
      expect(d.showsText("Premium'a bak"), isTrue);
      await d.screenshot('p4_play_06_limit');
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
      if (outsider != null) await disposeClient(tester, outsider.client);
    }
  }, skip: _skip != null);
}
