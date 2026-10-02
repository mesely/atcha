import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/supabase_providers.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/data/purchase_coordinator.dart';
import 'package:atcha/features/premium/data/purchase_verifier.dart';
import 'package:atcha/features/premium/data/store_gateway.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/premium/domain/store.dart';
import 'package:atcha/features/premium/presentation/paywall_screen.dart';
import 'package:atcha/features/premium/presentation/widgets/paywall_parts.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/settings/data/export_sharer.dart';
import 'package:atcha/features/settings/data/settings_repository.dart';
import 'package:atcha/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_account.dart';
import '../../fakes/fake_entitlement_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/recording_analytics.dart';
import '../../helpers/pump.dart';

class AccountKit {
  AccountKit({SessionSnapshot? session, Entitlement? entitlement})
    : sessionRepo = FakeSessionRepository(session ?? TestSessions.connected()),
      entitlement = FakeEntitlementRepository(entitlement ?? Entitlement.free);

  final FakeSessionRepository sessionRepo;
  final FakeEntitlementRepository entitlement;
  final store = FakeStoreGateway();
  final verifier = FakePurchaseVerifier();
  final settings = FakeSettingsRepository();
  final sharer = FakeExportSharer();
  final push = FakePushService();
  final analytics = RecordingAnalytics();
  final rpcs = <(String, Map<String, Object?>)>[];

  Future<List<Override>> overrides() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return [
      sharedPreferencesProvider.overrideWithValue(prefs),
      sessionRepositoryProvider.overrideWithValue(sessionRepo),
      entitlementRepositoryProvider.overrideWithValue(entitlement),
      storeGatewayProvider.overrideWithValue(store),
      purchaseVerifierProvider.overrideWithValue(verifier),
      settingsRepositoryProvider.overrideWithValue(settings),
      exportSharerProvider.overrideWithValue(sharer),
      pushServiceProvider.overrideWithValue(push),
      analyticsProvider.overrideWithValue(analytics),
      rpcInvokerProvider.overrideWithValue(
        (fn, params) async => rpcs.add((fn, params)),
      ),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 2, 10)),
    ];
  }

  Future<ProviderContainer> container() async {
    final c = ProviderContainer(overrides: await overrides());
    addTearDown(c.dispose);
    // Keep the session alive and wait until auth has delivered it.
    c.listen(sessionProvider, (_, _) {});
    for (var i = 0; i < 50 && c.read(sessionProvider).value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(c.read(sessionProvider).value, isNotNull);
    return c;
  }
}

Future<void> pumpAccount(
  WidgetTester tester,
  AccountKit kit,
  Widget child, {
  AtchaDevice device = AtchaDevice.standard,
  Brightness brightness = Brightness.light,
  bool forGolden = false,
}) async {
  await pumpScreen(
    tester,
    ProviderScope(overrides: await kit.overrides(), child: child),
    device: device,
    brightness: brightness,
    forGolden: forGolden,
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> golden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
).whenComplete(() => debugDisableShadows = true);

StorePurchase _purchase(StorePurchaseStatus status) => StorePurchase(
  productId: PremiumProducts.yearly,
  status: status,
  platform: 'app_store',
  receipt: 'signed-transaction',
  needsCompletion: true,
);

void main() {
  group('PurchaseCoordinator', () {
    test('a purchase is verified by the server, then completed; premium is re-read', () async {
      final kit = AccountKit();
      final c = await kit.container();
      final outcomes = <PurchaseOutcome>[];
      c.read(purchaseCoordinatorProvider).outcomes.listen(outcomes.add);
      await c.read(entitlementProvider.future);
      final fetchesBefore = kit.entitlement.fetchCount;

      await c
          .read(purchaseCoordinatorProvider)
          .handle(_purchase(StorePurchaseStatus.purchased));
      await pumpEventQueue();
      expect(kit.verifier.verified.single.receipt, 'signed-transaction');
      expect(kit.store.completed, [PremiumProducts.yearly]);
      expect(outcomes.single, isA<PurchaseVerified>());
      await c.read(entitlementProvider.future);
      expect(
        kit.entitlement.fetchCount,
        greaterThan(fetchesBefore),
        reason: 'premium comes from the server',
      );
      expect(kit.analytics.names, contains(AnalyticsEvent.purchaseCompleted));
    });

    test('a purchase the server refuses is never completed and never grants premium', () async {
      final kit = AccountKit();
      kit.verifier.problem = PurchaseProblem.unavailable;
      final c = await kit.container();
      final outcomes = <PurchaseOutcome>[];
      c.read(purchaseCoordinatorProvider).outcomes.listen(outcomes.add);
      await c
          .read(purchaseCoordinatorProvider)
          .handle(_purchase(StorePurchaseStatus.purchased));
      await pumpEventQueue();
      expect(kit.store.completed, isEmpty);
      expect(
        (outcomes.single as PurchaseFailed).problem,
        PurchaseProblem.unavailable,
      );
      expect(c.read(isPremiumProvider), isFalse);
    });

    test(
      'a cancelled purchase is recorded and closed; pending only reports',
      () async {
        final kit = AccountKit();
        final c = await kit.container();
        final outcomes = <PurchaseOutcome>[];
        c.read(purchaseCoordinatorProvider).outcomes.listen(outcomes.add);
        await c
            .read(purchaseCoordinatorProvider)
            .handle(_purchase(StorePurchaseStatus.canceled));
        await c
            .read(purchaseCoordinatorProvider)
            .handle(_purchase(StorePurchaseStatus.pending));
        await pumpEventQueue();
        expect(outcomes.map((o) => o.runtimeType), [
          PurchaseCanceled,
          PurchasePending,
        ]);
        expect(kit.verifier.verified, isEmpty);
        expect(kit.analytics.names, contains(AnalyticsEvent.purchaseCancelled));
      },
    );

    test('restored purchases go through the same verification', () async {
      final kit = AccountKit();
      final c = await kit.container();
      await c
          .read(purchaseCoordinatorProvider)
          .handle(_purchase(StorePurchaseStatus.restored));
      expect(kit.verifier.verified, hasLength(1));
      expect(kit.analytics.names, contains(AnalyticsEvent.purchaseRestored));
    });
  });

  group('PaywallScreen', () {
    testWidgets('prices come from the store; continue buys the selected plan', (
      tester,
    ) async {
      final kit = AccountKit();
      await pumpAccount(tester, kit, const PaywallScreen(source: 'pack'));
      expect(find.text('399,99 TL'), findsOneWidget);
      expect(find.text('49,99 TL'), findsOneWidget);
      // Monthly (the shorter commitment) is preselected.
      final monthly = tester.widget<PlanCard>(
        find.widgetWithText(PlanCard, 'Aylık'),
      );
      expect(monthly.selected, isTrue);
      // The person picks yearly.
      await tester.ensureVisible(find.text('Yıllık'));
      await tester.pump();
      await tester.tap(find.text('Yıllık'));
      await tester.pump();
      await tester.tap(find.text('Devam et'));
      await tester.pump();
      expect(kit.store.bought, [PremiumProducts.yearly]);
      expect(
        kit.analytics.names,
        containsAll([
          AnalyticsEvent.premiumViewed,
          AnalyticsEvent.purchaseStarted,
        ]),
      );
      // Let the entrance staggers finish.
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('no store: honest message, nothing to buy, no invented price', (
      tester,
    ) async {
      final kit = AccountKit()..store.available = false;
      await pumpAccount(tester, kit, const PaywallScreen());
      expect(find.text('Mağazaya ulaşılamıyor'), findsOneWidget);
      expect(find.textContaining('TL'), findsNothing);
      await tester.tap(find.text('Devam et'));
      await tester.pump();
      expect(kit.store.bought, isEmpty);
    });

    testWidgets('a server refusal after purchase is explained', (tester) async {
      final kit = AccountKit();
      kit.verifier.problem = PurchaseProblem.receiptInUse;
      await pumpAccount(tester, kit, const PaywallScreen());
      kit.store.emit(_purchase(StorePurchaseStatus.purchased));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        find.text(
          'Bu mağaza hesabındaki abonelik başka bir ATCHA hesabına bağlı.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'when the partner bought it, the screen says so, without a price',
      (tester) async {
        final kit = AccountKit(
          entitlement: Entitlement(
            isPremium: true,
            purchasedByPartner: true,
            willRenew: true,
            expiresAt: DateTime(2026, 11, 2),
          ),
        );
        await pumpAccount(tester, kit, const PaywallScreen());
        expect(find.text('Premium açık.'), findsOneWidget);
        expect(find.text("Hilal Premium'u ikiniz için açtı."), findsOneWidget);
        expect(
          find.text('Aboneliği yönet'),
          findsNothing,
          reason: 'only the buyer manages it',
        );
      },
    );
  });

  group('SettingsScreen', () {
    testWidgets(
      'the flirty switch sets only my consent and never shows the partner\'s',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(tester, kit, const SettingsScreen());
        expect(
          find.text('İkiniz de açarsanız gelir. Partnerin seçimini göremez.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Flörtöz sorular'));
        await tester.pump();
        await tester.pump();
        expect(kit.settings.consents, [true]);
      },
    );

    testWidgets(
      'unlinking explains, offers export, then needs the typed word',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(
          tester,
          kit,
          const SettingsScreen(),
          device: AtchaDevice.standard.withHeight(2000),
        );
        await tester.tap(find.text('Bağlantıyı kaldır'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('30 gün içinde yeniden bağlanırsanız'),
          findsOneWidget,
        );
        expect(find.text('Önce verilerimi indir'), findsOneWidget);
        await tester.tap(find.text('Bağlantıyı kaldır').last);
        await tester.pumpAndSettle();
        expect(find.text('Bağlantı kaldırılsın mı?'), findsOneWidget);
        // Confirm stays disabled until the word is typed.
        await tester.tap(find.text('Bağlantıyı kaldır').last);
        await tester.pump();
        expect(kit.settings.leaves, 0);
        await tester.enterText(find.byType(EditableText).last, 'KALDIR');
        await tester.pump();
        await tester.tap(find.text('Bağlantıyı kaldır').last);
        await tester.pump();
        await tester.pump();
        expect(kit.settings.leaves, 1);
      },
    );

    testWidgets('deleting the account needs the typed word, then signs out', (
      tester,
    ) async {
      final kit = AccountKit();
      await pumpAccount(
        tester,
        kit,
        const SettingsScreen(),
        device: AtchaDevice.standard.withHeight(2000),
      );
      await tester.tap(find.text('Hesabımı sil'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('mağaza ayarlarından ayrıca iptal'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(EditableText).last, 'sil');
      await tester.pump();
      await tester.tap(find.text('Hesabımı kalıcı olarak sil'));
      await tester.pump();
      await tester.pump();
      expect(kit.settings.deletes, 1);
      expect(kit.sessionRepo.snapshot, isNull, reason: 'signed out locally');
    });

    testWidgets('export shares a dated JSON file', (tester) async {
      final kit = AccountKit();
      await pumpAccount(
        tester,
        kit,
        const SettingsScreen(),
        device: AtchaDevice.standard.withHeight(2000),
      );
      await tester.tap(find.text('Verilerimi indir'));
      await tester.pump();
      await tester.pump();
      expect(kit.sharer.shared.single.$1, 'atcha-2026-10-02.json');
    });

    testWidgets(
      'notification switches save; asking for permission registers the device',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(
          tester,
          kit,
          const SettingsScreen(),
          device: AtchaDevice.standard.withHeight(2000),
        );
        await tester.tap(find.text('Nazik hatırlatma'));
        await tester.pump();
        expect(kit.settings.prefs.gentleReminder, isTrue);
        await tester.tap(find.text('Bildirimlere izin ver'));
        await tester.pump();
        await tester.pump();
        expect(kit.push.requests, 1);
        expect(
          kit.rpcs.where((r) => r.$1 == 'register_device').single.$2['p_token'],
          'fcm-token-1234567890',
        );
      },
    );
  });

  group('pushRoute', () {
    const item = '0f8fad5b-d9cb-469f-a165-70867728950e';
    test('opens the thing the notification is about, falls back to Today', () {
      expect(
        pushRoute(const PushTap(kind: 'reveal_ready', refId: item)),
        '/answer/$item',
      );
      expect(
        pushRoute(const PushTap(kind: 'game_turn', refId: item)),
        '/play/session/$item',
      );
      expect(pushRoute(const PushTap(kind: 'game_results')), '/play');
      expect(pushRoute(const PushTap(kind: 'anniversary')), '/us');
      expect(
        pushRoute(const PushTap(kind: 'partner_answered', refId: '../../x')),
        '/today',
      );
      expect(
        pushRoute(const PushTap(kind: 'something_new', refId: item)),
        '/today',
      );
      expect(
        PushTap.fromData({'kind': 'daily_ready', 'ref_id': ''}).refId,
        isNull,
      );
    });
  });

  group('renders', () {
    testWidgets('settings', (tester) async {
      await pumpAccount(
        tester,
        AccountKit(),
        const SettingsScreen(),
        device: AtchaDevice.standard.withHeight(2100),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('settings');
    });

    testWidgets('settings dark', (tester) async {
      await pumpAccount(
        tester,
        AccountKit(),
        const SettingsScreen(),
        brightness: Brightness.dark,
        forGolden: true,
      );
      await golden('settings_dark');
    });

    testWidgets('paywall', (tester) async {
      await pumpAccount(
        tester,
        AccountKit(),
        const PaywallScreen(),
        device: AtchaDevice.standard.withHeight(1100),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('paywall');
    });

    testWidgets('paywall, store unavailable', (tester) async {
      await pumpAccount(
        tester,
        AccountKit()..store.available = false,
        const PaywallScreen(),
        forGolden: true,
      );
      await golden('paywall_no_store');
    });

    testWidgets('paywall, premium by partner', (tester) async {
      final kit = AccountKit(
        entitlement: Entitlement(
          isPremium: true,
          purchasedByPartner: true,
          willRenew: true,
          expiresAt: DateTime(2026, 11, 2),
        ),
      );
      await pumpAccount(tester, kit, const PaywallScreen(), forGolden: true);
      await golden('paywall_active');
    });
  });
}
