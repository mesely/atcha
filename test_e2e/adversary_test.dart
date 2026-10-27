// Functional adversary (prompt.md §34) against the real backend: the things
// impatient fingers, flaky phones and curious users do.
@Tags(['e2e'])
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/driver.dart';
import 'support/flows.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

void main() {
  testWidgets('double-tapping "Gönder" stores one answer and sends it once', (
    tester,
  ) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    try {
      final aId = await signUpAndOnboardApi(d, 'Jale');
      b = await linkPartnerApi(d, 'Kaan');
      await d.launch();
      await landOnToday(d);
      final item = await todayItem(d);
      final itemId = item['id']! as String;
      await d.tapText('Cevapla');
      await answerInUi(d, item, 'Uzun bir telefon konuşması.', submit: false);

      // Two taps inside one frame, before anything rebuilds.
      final send = find.text('Mühürle ve gönder');
      await tester.tap(send.last);
      await tester.tap(send.last, warnIfMissed: false);
      await tester.pump();
      if (send.hitTestable().evaluate().isNotEmpty) {
        await tester.tap(send.last, warnIfMissed: false);
      }
      await d.untilServer(
        () async =>
            (await admin.answers(itemId: itemId, userId: aId)).isNotEmpty,
        reason: 'answer stored',
      );
      await d.settle(rounds: 20);

      expect(
        await d.api(() => admin.answers(itemId: itemId, userId: aId)),
        hasLength(1),
      );
      expect(submitsSent(d), 1, reason: 'one submit_answer request');
      expect(
        await analyticsCount(d, admin, aId, 'activity_answered'),
        1,
        reason: 'one activity_answered event',
      );
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);

  testWidgets('leaving with the back gesture right after "Gönder" still '
      'delivers the answer', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    try {
      final aId = await signUpAndOnboardApi(d, 'Lale');
      b = await linkPartnerApi(d, 'Mert');
      await d.launch();
      await landOnToday(d);
      final item = await todayItem(d);
      final itemId = item['id']! as String;
      await d.tapText('Cevapla');
      await answerInUi(d, item, 'Sabah kahvesi.', submit: false);

      await tester.tap(find.text('Mühürle ve gönder').last);
      // Android back / iOS swipe in the same frame as the tap.
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.navigation.name,
        SystemChannels.navigation.codec.encodeMethodCall(
          const MethodCall('popRoute'),
        ),
        (_) {},
      );
      await d.untilLocation('/today');
      await d.untilServer(
        () async =>
            (await admin.answers(itemId: itemId, userId: aId)).length == 1,
        reason: 'the answer reached the server after leaving the screen',
      );
      await d.untilText('Mert cevaplayınca ikisi birlikte açılır');
      await d.screenshot('x01_today_after_back_mid_submit');
      // Today seals it (an envelope, not a quote); the row above holds the
      // text.
      expect(
        d.showsText('Cevabın mühürlendi'),
        isTrue,
        reason: '${d.visibleTexts().join(' | ')}\n${d.network.log.join('\n')}',
      );
      expect(submitsSent(d), 1);
      d.expectCleanFrame();
      await d.screenshot('x01_today_after_back_mid_submit');
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);

  testWidgets('a refresh that fails for lack of network keeps the user '
      'signed in', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    try {
      await signUpAndOnboardApi(d, 'Nur');
      await d.launch();
      await landOnToday(d);
      await d.untilText('Cevapla');

      // What supabase_flutter's refresh timer does on a dead network:
      // GoTrue reports a retryable error on the auth stream.
      await d.goOffline();
      await d.api(() async {
        try {
          await d.client.auth.refreshSession();
        } on Object {
          // Expected: no network.
        }
      });
      await d.settle(rounds: 10);
      expect(d.location(), '/today', reason: 'still signed in, still Today');
      expect(d.showsText('Her gün biraz daha yakın.'), isFalse);
      d.expectCleanFrame();
      await d.screenshot('x02_today_offline_refresh_failed');
      await d.goOnline();
    } finally {
      await d.dispose();
    }
  }, skip: _skip != null);

  testWidgets('signed out everywhere from another device: the next token '
      'refresh returns the app to Welcome cleanly', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    SupabaseClient? other;
    try {
      await signUpAndOnboardApi(d, 'Oya');
      final email = d.client.auth.currentUser!.email!;
      await d.launch();
      await landOnToday(d);
      await d.untilText('Cevapla');

      // The same person on another phone: "sign out of all devices".
      other = await d.api(() async {
        final c = SupabaseClient(
          d.env.url,
          d.env.anonKey,
          httpClient: SwitchableNetwork(),
          authOptions: const AuthClientOptions(
            autoRefreshToken: false,
            authFlowType: AuthFlowType.implicit,
          ),
        );
        await c.auth.signInWithPassword(
          email: email,
          password: 'Pw-$runId-x9!',
        );
        await c.auth.signOut(scope: SignOutScope.global);
        return c;
      });

      // This phone's refresh token is now dead; its next refresh fails.
      await d.api(() async {
        try {
          await d.client.auth.refreshSession();
        } on AuthException {
          // Expected: refresh token revoked.
        }
      });
      await d.untilLocation('/welcome');
      await d.untilText('Her gün biraz daha yakın.');
      await d.settle(rounds: 30);
      d.expectCleanFrame();
      await d.screenshot('x03_welcome_after_remote_signout');

      // Nothing of the old session lingers on the way back in.
      await d.tapText('Başlayalım');
      await d.untilText('E-postanla başlayalım.');
      expect(d.showsText('Oya'), isFalse);
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      if (other != null) await disposeClient(tester, other);
    }
  }, skip: _skip != null);

  testWidgets('a notification-style link to another couple\'s item shows '
      'not-found and leaks nothing', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final others = <Partner>[];
    Partner? b;
    try {
      // Another couple, both answered: the juiciest target.
      final x = await d.api(() => Partner.create(d.env, 'Pelin'));
      final y = await d.api(() => Partner.create(d.env, 'Rıza'));
      others.addAll([x, y]);
      final theirItem = await d.api(() async {
        await x.today();
        await y.acceptInvite(await x.createInvite());
        final item = ((await x.today())['item']! as Map)
            .cast<String, Object?>();
        await x.answer(item, 'Pelin\'in gizli cevabı');
        await y.answer(item, 'Rıza\'nın gizli cevabı');
        return item;
      });
      final theirPrompt = promptOf(theirItem);

      await signUpAndOnboardApi(d, 'Selin');
      b = await linkPartnerApi(d, 'Tolga');
      await d.launch();
      await landOnToday(d);
      final mine = await todayItem(d);
      await d.untilText('Cevapla');

      unawaited(d.router.push('/answer/${theirItem['id']}'));
      await d.untilShows('Bu soru açılamıyor.');
      final texts = d.visibleTexts().join(' | ');
      expect(texts, isNot(contains('gizli cevabı')));
      expect(texts, isNot(contains('Pelin')));
      expect(texts, isNot(contains('Rıza')));
      if (promptOf(mine) != theirPrompt) {
        expect(texts, isNot(contains(theirPrompt)));
      }
      d.expectCleanFrame();
      await d.screenshot('x04_foreign_item_not_found');

      // A made-up id and a malformed one behave the same.
      d.router.go('/today');
      await d.untilLocation('/today');
      unawaited(d.router.push('/answer/${uuid()}'));
      await d.untilShows('Bu soru açılamıyor.');
      d.expectCleanFrame();
      d.router.go('/today');
      await d.untilLocation('/today');
      unawaited(d.router.push('/answer/not-a-uuid'));
      await d.untilShows('Bu soru açılamıyor.');
      d.expectCleanFrame();
      await d.screenshot('x05_malformed_item_id');
    } finally {
      await d.dispose();
      for (final p in others) {
        await disposeClient(tester, p.client);
      }
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);
}
