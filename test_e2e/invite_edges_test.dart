// Scenario D: invite codes that must not work, through the UI, against the
// real `preview_invite` / `accept_invite`.
@Tags(['e2e'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

void main() {
  testWidgets('D: unknown, malformed, own and post-connection codes each get '
      'their Turkish explanation', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final partners = <Partner>[];
    try {
      await signUpAndOnboardApi(d, 'Gül');
      await d.launch();
      await landOnToday(d);

      // Today → "Partnerini davet et" → Connect, "Kodu gir".
      await d.tapText('Partnerini davet et');
      await d.untilLocation('/connect');
      String? ownCode;
      await d.until(
        () => (ownCode = inviteCodeOnScreen(d)) != null,
        reason: 'own invite code on the connect screen',
      );
      await d.tapText('Davet kodum var');
      await d.untilText('Eşinizin gönderdiği 8 karakterlik kodu yazın.');

      // A well-formed code nobody issued.
      await d.type('ZZZZ2222');
      await d.untilShows('Bu davet artık geçerli değil.');
      d.expectCleanFrame();
      await d.screenshot('d01_code_unknown');

      // Not a code at all: 0/O/1/I are outside the alphabet.
      await d.type('OOOO1111');
      await d.settle(rounds: 10);
      await d.untilShows('Bu bir davet kodu değil.');
      d.expectCleanFrame();
      await d.screenshot('d02_code_malformed');

      // Your own code.
      await d.type(ownCode!);
      await d.untilShows('Bu sizin davetiniz.');
      expect(d.showsText('Davetimi göster'), isTrue);
      d.expectCleanFrame();
      await d.screenshot('d03_code_own');

      // A partner joins with Gül's code; afterwards an old link (Gül's own,
      // now used) and someone else's fresh invite both say "already
      // connected", without exposing whose invite it is.
      final partner = await d.api(() => Partner.create(d.env, 'Hakan'));
      partners.add(partner);
      await d.api(() => partner.acceptInvite(ownCode!));
      final stranger = await d.api(() => Partner.create(d.env, 'İpek'));
      partners.add(stranger);
      final strangerCode = await d.api(stranger.createInvite);

      // The connect screen notices the link on its next session refresh.
      await d.backgroundAndResume();
      await d.untilText('Bağlandınız.');
      await d.tapText('Devam et');
      await d.untilLocation('/today');

      d.router.go('/join/$ownCode');
      await d.untilShows('Zaten bir çiftin parçasısın.');
      d.expectCleanFrame();
      await d.screenshot('d04_stale_link_after_connect');

      d.router.go('/today');
      await d.untilLocation('/today');
      d.router.go('/i/$strangerCode');
      await d.untilShows('Zaten bir çiftin parçasısın.');
      expect(d.showsText('İpek'), isFalse, reason: 'no inviter name leaks');
      d.expectCleanFrame();
      await d.screenshot('d05_other_invite_when_connected');

      // The server agrees: accepting is refused, the couple is unchanged.
      final session =
          (await d.api(() => d.client.rpc<Object?>('get_session_state')))!
              as Map;
      expect((session['partner']! as Map)['display_name'], 'Hakan');
    } finally {
      await d.dispose();
      for (final p in partners) {
        await disposeClient(tester, p.client);
      }
    }
  }, skip: _skip != null);
}
