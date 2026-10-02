// Phase 4, account and privacy controls against the real backend: the
// private flirty opt-in (O-11), premium decided by the server for the whole
// couple, a purchase the real verify-purchase function refuses, export,
// unlinking and account deletion.
@Tags(['e2e'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:atcha/features/premium/data/store_gateway.dart';
import 'package:atcha/features/premium/domain/store.dart';
import 'package:atcha/features/settings/data/export_sharer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../test/fakes/fake_account.dart';
import 'support/driver.dart';
import 'support/flows.dart';
import 'support/phase4.dart';
import 'support/stack.dart';

final _skip = StackEnv.skipReason();

bool _stackHas(String line) =>
    File(Platform.environment['ATCHA_STACK_ENV'] ?? StackEnv.path)
        .existsSync() &&
    File(Platform.environment['ATCHA_STACK_ENV'] ?? StackEnv.path)
        .readAsLinesSync()
        .contains(line);

Future<void> openSettings(Driver d) async {
  await d.tapLabel('Profil ve ayarlar');
  await d.untilText('Ayarlar');
  await d.settle(rounds: 10);
}

/// A subscription row exactly as verify-purchase writes it (service role).
Future<void> grantPurchase(
  Driver d,
  Admin admin,
  String userId, {
  String status = 'active',
  Duration validFor = const Duration(days: 30),
}) => d.api(
  () => admin.client.from('purchases').insert({
    'user_id': userId,
    'platform': 'app_store',
    'product_id': PremiumProducts.monthly,
    'store_ref': 'e2e_${uuid()}',
    'status': status,
    'auto_renewing': status == 'active',
    'expires_at': DateTime.now().toUtc().add(validFor).toIso8601String(),
    'environment': 'sandbox',
  }),
);

void main() {
  testWidgets('O-11: my flirty opt-in stays private until we both opt in', (
    tester,
  ) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    try {
      final aId = await signUpAndOnboardApi(d, 'Kerem');
      b = await linkPartnerApi(d, 'Asya');
      await d.launch();
      await landOnToday(d);
      await openSettings(d);
      await d.scrollUntil(find.text('Flörtöz sorular'));
      await d.tapText('Flörtöz sorular');
      await d.untilShows('Senin tarafın açık.');
      await d.screenshot('p4_acc_01_flirty_mine');

      final consent = await d.api(
        () => admin.client
            .from('tone_consents')
            .select('allow_flirty')
            .eq('user_id', aId)
            .single(),
      );
      expect(consent['allow_flirty'], isTrue);

      // Nothing about it reaches the partner.
      final bState = (await d.api(() => b!.rpc('get_session_state')))! as Map;
      expect((bState['partner'] as Map).containsKey('allow_flirty'), isFalse);
      expect((bState['couple'] as Map)['flirty_enabled'], isFalse);
      expect(
        await d.api(() => b!.client.from('tone_consents').select()),
        isEmpty,
      );
      final profileProbe = await d.api(() async {
        try {
          await b!.client.from('profiles').select('allow_flirty');
          return 'readable';
        } on PostgrestException {
          return 'refused';
        }
      });
      expect(profileProbe, 'refused');

      // B opts in too: both now see it is mutual.
      expect(
        await d.api(() => b!.rpc('set_flirty_consent', {'p_allow': true})),
        isTrue,
      );
      await d.backgroundAndResume();
      await d.untilText('İkiniz de açtınız. Flörtöz sorular gelebilir.');
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);

  testWidgets(
    'premium is the server\'s word, for the whole couple: one '
    'partner\'s subscription unlocks packs for both, expiry locks them again',
    (tester) async {
      final d = Driver(tester, StackEnv.tryLoad()!);
      await d.boot();
      final admin = Admin(d.env);
      Partner? b;
      try {
        await signUpAndOnboardApi(d, 'Emre');
        b = await linkPartnerApi(d, 'Defne');
        await d.launch();
        await landOnToday(d);

        await d.tapText('Oyna');
        await d.tapText('Beni Ne Kadar Tanıyorsun?');
        await d.untilText('Başla');
        expect(d.showsText('Premium ile açılır'), isTrue);

        // B subscribes (the row verify-purchase writes after Apple/Google).
        await grantPurchase(d, admin, b.id);
        await d.tapLabel('Geri');
        await d.settle();
        await d.tapText('Beni Ne Kadar Tanıyorsun?');
        await d.untilText('Başla');
        await d.until(
          () => !d.showsText('Premium ile açılır'),
          reason: 'premium packs unlock once the server says so',
        );
        expect(d.showsText('Para'), isTrue);

        // The paywall says who opened it; no price, no second purchase.
        unawaited(d.router.push<Object?>('/premium?source=e2e'));
        await d.untilText('Premium açık.');
        expect(d.showsText("Defne Premium'u ikiniz için açtı."), isTrue);
        await d.screenshot('p4_acc_02_premium_partner');

        // Cancelled but not yet expired: still premium until the end date.
        await d.api(
          () => admin.client
              .from('purchases')
              .update({'status': 'cancelled', 'auto_renewing': false})
              .eq('user_id', b!.id),
        );
        final stillOn =
            (await d.api(() => d.client.rpc<Object?>('my_entitlement')))!
                as Map;
        expect(stillOn['is_premium'], isTrue);

        // Expired: locked again for both.
        await d.api(
          () => admin.client
              .from('purchases')
              .update({
                'status': 'expired',
                'expires_at': DateTime.now()
                    .toUtc()
                    .subtract(const Duration(days: 1))
                    .toIso8601String(),
              })
              .eq('user_id', b!.id),
        );
        final off =
            (await d.api(() => d.client.rpc<Object?>('my_entitlement')))!
                as Map;
        expect(off['is_premium'], isFalse);
        await d.tapLabel('Kapat');
        await d.settle();
        unawaited(d.router.push<Object?>('/premium?source=e2e'));
        await d.untilText('Birlikte daha derine.');
        d.expectCleanFrame();
      } finally {
        await d.dispose();
        await disposeClient(tester, admin.client);
        if (b != null) await disposeClient(tester, b.client);
      }
    },
    skip: _skip != null,
  );

  testWidgets('a purchase the real verify-purchase function cannot verify '
      'is never completed and grants nothing', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    final store = FakeStoreGateway();
    Partner? b;
    try {
      final aId = await signUpAndOnboardApi(d, 'Onur');
      b = await linkPartnerApi(d, 'Su');
      await d.launch(extra: [storeGatewayProvider.overrideWithValue(store)]);
      await landOnToday(d);
      unawaited(d.router.push<Object?>('/premium?source=e2e'));
      await d.untilText('Birlikte daha derine.');
      await d.untilText('49,99 TL');
      await d.tapText('Devam et');
      expect(store.bought, [PremiumProducts.monthly]);

      // The store reports success; the server (no Apple/Google credentials
      // locally) answers 503 store_not_configured.
      store.emit(
        const StorePurchase(
          productId: PremiumProducts.monthly,
          status: StorePurchaseStatus.purchased,
          platform: 'app_store',
          receipt: 'not-a-real-transaction',
          needsCompletion: true,
        ),
      );
      await d.untilShows('Satın alım şu anda doğrulanamıyor.');
      await d.screenshot('p4_acc_03_purchase_refused');
      expect(store.completed, isEmpty, reason: 'only completed after a 200');
      final ent =
          (await d.api(() => d.client.rpc<Object?>('my_entitlement')))! as Map;
      expect(ent['is_premium'], isFalse);
      expect(
        await d.api(
          () => admin.client.from('purchases').select('id').eq('user_id', aId),
        ),
        isEmpty,
      );
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null || !_stackHas('FUNCTIONS_MODE=deno'));

  testWidgets('export holds our answers and memories and nothing of another '
      'couple; unlinking (explained, typed) closes the space for both', (
    tester,
  ) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final sharer = CapturingExportSharer();
    Partner? b;
    Partner? other;
    try {
      await signUpAndOnboardApi(d, 'Baran');
      b = await linkPartnerApi(d, 'Ada');
      final item = await todayItem(d);
      await d.api(
        () => d.client.rpc<Object?>(
          'submit_answer',
          params: {
            'p_item': item['id'],
            'p_value': valueFor(item, text: 'Baran yazdı'),
            'p_prediction': null,
            'p_client_id': uuid(),
          },
        ),
      );
      final couple =
          (((await d.api(() => d.client.rpc<Object?>('get_session_state')))!
                      as Map)['couple']!
                  as Map)['id']!
              as String;
      await d.api(
        () => d.client.from('memories').insert({
          'couple_id': couple,
          'title': 'Ada ile ilk kahve',
          'happened_on': '2026-09-20',
        }),
      );
      other = await d.api(() => Partner.create(d.env, 'Cem'));
      final otherCouple =
          ((await d.api(() => other!.today()))['couple']! as Map)['id']!
              as String;
      await d.api(
        () => other!.client.from('memories').insert({
          'couple_id': otherCouple,
          'title': 'BAŞKA ÇİFTİN ANISI',
          'happened_on': '2026-09-21',
        }),
      );

      await d.launch(extra: [exportSharerProvider.overrideWithValue(sharer)]);
      await landOnToday(d);
      await openSettings(d);
      await d.scrollUntil(find.text('Verilerimi indir'));
      await d.tapText('Verilerimi indir');
      await d.until(() => sharer.files.isNotEmpty, reason: 'export shared');
      final json = jsonDecode(sharer.files.single.$2) as Map;
      expect(
        sharer.files.single.$1,
        matches(RegExp(r'^atcha-\d{4}-\d{2}-\d{2}\.json$')),
      );
      expect(jsonEncode(json['answers']), contains('Baran yazdı'));
      expect(jsonEncode(json['memories']), contains('Ada ile ilk kahve'));
      expect(sharer.files.single.$2, isNot(contains('BAŞKA ÇİFTİN ANISI')));

      // Unlink: the explanation, then the typed word.
      await d.tapText('Bağlantıyı kaldır');
      await d.untilShows('30 gün içinde yeniden bağlanırsanız');
      await d.screenshot('p4_acc_04_unlink_sheet');
      await d.tapText('Bağlantıyı kaldır');
      await d.untilText('Bağlantı kaldırılsın mı?');
      await d.type(
        'kaldır',
        index: d.tester.widgetList(find.byType(EditableText)).length - 1,
      );
      await d.settle(rounds: 2);
      await d.tapText('Bağlantıyı kaldır');
      await d.untilLocation('/today');

      // Both lost access at once.
      expect(await d.api(() => b!.client.from('memories').select()), isEmpty);
      expect(await d.api(() => d.client.from('memories').select()), isEmpty);
      final bState = (await d.api(() => b!.rpc('get_session_state')))! as Map;
      expect(bState['partner'], isNull);
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      if (b != null) await disposeClient(tester, b.client);
      if (other != null) await disposeClient(tester, other.client);
    }
  }, skip: _skip != null);

  testWidgets('deleting the account (typed word) removes it and the shared '
      'space; the partner hears the space closed', (tester) async {
    final d = Driver(tester, StackEnv.tryLoad()!);
    await d.boot();
    final admin = Admin(d.env);
    Partner? b;
    try {
      final email = uniqueEmail('Ilgaz');
      await d.api(() async {
        await d.client.auth.signUp(email: email, password: 'Pw-$runId-x9!');
        await d.client.rpc<Object?>(
          'complete_onboarding',
          params: {'p_display_name': 'Ilgaz', 'p_timezone': 'Europe/Istanbul'},
        );
      });
      b = await linkPartnerApi(d, 'Rüya');
      await d.launch();
      await landOnToday(d);
      await openSettings(d);
      await d.scrollUntil(find.text('Hesabımı sil'));
      await d.tapText('Hesabımı sil');
      await d.untilText('Hesabın silinsin mi?');
      await d.screenshot('p4_acc_05_delete');
      await d.type(
        'sil',
        index: d.tester.widgetList(find.byType(EditableText)).length - 1,
      );
      await d.settle(rounds: 2);
      await d.tapText('Hesabımı kalıcı olarak sil');
      await d.untilText('Her gün biraz daha yakın.');

      expect(await d.api(() => admin.userIdFor(email)), isNull);
      final bState = (await d.api(() => b!.rpc('get_session_state')))! as Map;
      expect(bState['partner'], isNull);
      final outbox = await d.api(
        () => admin.client
            .from('notification_outbox')
            .select('kind')
            .eq('user_id', b!.id)
            .eq('kind', 'partner_left'),
      );
      expect(outbox, hasLength(1));
      d.expectCleanFrame();
    } finally {
      await d.dispose();
      await disposeClient(tester, admin.client);
      if (b != null) await disposeClient(tester, b.client);
    }
  }, skip: _skip != null);
}
