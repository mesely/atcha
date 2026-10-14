import 'dart:typed_data';

import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/core/supabase/supabase_providers.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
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
import 'package:atcha/features/settings/data/avatar_repository.dart';
import 'package:atcha/features/settings/data/export_sharer.dart';
import 'package:atcha/features/settings/data/settings_repository.dart';
import 'package:atcha/features/settings/domain/notification_prefs.dart';
import 'package:atcha/features/settings/presentation/notification_settings_screen.dart';
import 'package:atcha/features/settings/presentation/profile_screen.dart';
import 'package:atcha/features/settings/presentation/safety_screen.dart';
import 'package:atcha/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_account.dart';
import '../../fakes/fake_entitlement_repository.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_space_repositories.dart';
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
  final picker = FakePhotoPicker();
  final processor = FakePhotoProcessor();
  late final avatars = FakeAvatarRepository(userId: TestSessions.me)
    // The server reports the new path in the session state.
    ..onChanged = (path) => sessionRepo.snapshot = SessionSnapshot.fromJson({
      ...sessionRepo.snapshot!.toJson(),
      'avatar_path': path,
    });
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
      photoPickerProvider.overrideWithValue(picker),
      photoProcessorProvider.overrideWithValue(processor),
      avatarRepositoryProvider.overrideWithValue(avatars),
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
  double textScale = 1,
  bool forGolden = false,
}) async {
  await pumpScreen(
    tester,
    ProviderScope(overrides: await kit.overrides(), child: child),
    device: device,
    brightness: brightness,
    textScale: textScale,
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
      // 1.0.3 explains free vs Atcha+ first; the plans sit below the fold.
      await tester.scrollUntilVisible(
        find.text('399,99 TL'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('399,99 TL'), findsOneWidget);
      expect(find.text('49,99 TL'), findsOneWidget);
      // Monthly (the shorter commitment) is preselected.
      final monthly = tester.widget<PlanCard>(
        find.widgetWithText(PlanCard, 'Aylık'),
      );
      expect(monthly.selected, isTrue);
      final footer = find.byKey(const ValueKey('premium_selected_plan'));
      expect(tester.widget<Text>(footer).data, 'Aylık · 49,99 TL');
      expect(tester.getRect(footer).bottom, lessThan(852 - 34));
      // The person picks yearly.
      await tester.ensureVisible(find.text('Yıllık'));
      await tester.pump();
      await tester.tap(find.text('Yıllık'));
      await tester.pump();
      expect(tester.widget<Text>(footer).data, 'Yıllık · 399,99 TL');
      // The total and the renewal date sit on the same screen (report 5).
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('premium_selected_renewal')),
            )
            .data,
        allOf(
          startsWith('Toplam 399,99 TL, yılda bir kez. Bugün başlarsan '),
          contains('tarihinde yenilenir'),
        ),
      );
      // What never costs anything is said plainly.
      final free = find.byKey(const ValueKey('premium_always_free'));
      for (final line in [
        "Bugün’den her gün bir deneyim",
        'Haftanın oyunu',
        'Konuş',
        'Anılar',
        'Zaman kapsülü',
      ]) {
        expect(
          find.descendant(of: free, matching: find.textContaining(line)),
          findsOneWidget,
          reason: line,
        );
      }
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

    testWidgets(
      'selected price and recurrence stay visible at 360px and 2× text',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(
          tester,
          kit,
          const PaywallScreen(),
          device: AtchaDevice.small,
          textScale: 2,
        );
        final price = find.byKey(const ValueKey('premium_selected_plan'));
        final recurrence = find.byKey(
          const ValueKey('premium_selected_renewal'),
        );
        expect(tester.widget<Text>(price).data, 'Aylık · 49,99 TL');
        expect(
          tester.widget<Text>(recurrence).data,
          startsWith('49,99 TL, ayda bir kez.'),
        );
        expect(tester.getRect(price).top, greaterThan(24));
        expect(tester.getRect(recurrence).bottom, lessThan(690 - 16));
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Devam et'));
        await tester.pump();
        expect(kit.store.bought, [PremiumProducts.monthly]);
        await tester.pump(const Duration(seconds: 2));
      },
    );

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
          'Bu mağaza hesabındaki abonelik başka bir Atcha HS hesabına bağlı.',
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
        expect(find.text('Atcha+ açık.'), findsOneWidget);
        expect(find.text("Hilal Atcha+'ı ikiniz için açtı."), findsOneWidget);
        expect(
          find.text('Aboneliği yönet'),
          findsNothing,
          reason: 'only the buyer manages it',
        );
      },
    );

    testWidgets('a private-beta grant reads as such, with no store '
        'subscription to manage', (tester) async {
      final kit = AccountKit(
        entitlement: const Entitlement(
          isPremium: true,
          purchasedByMe: true,
          platform: 'manual',
          productId: 'atcha_private_beta',
          status: 'active',
        ),
      );
      await pumpAccount(tester, kit, const PaywallScreen());
      expect(find.text('Atcha+ açık.'), findsOneWidget);
      expect(find.text('Özel beta erişimi'), findsOneWidget);
      expect(find.text('Aboneliği yönet'), findsNothing);
    });
  });

  group('SettingsScreen', () {
    testWidgets(
      'the flirty switch sets only my consent and never shows the partner\'s',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(tester, kit, const SettingsScreen());
        await tester.scrollUntilVisible(
          find.text('Flörtöz sorular'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        // The partner's choice is never shown (the old explainer line went
        // with the 1.0.5 settings simplification).
        expect(find.textContaining('Partnerin'), findsNothing);
        await tester.ensureVisible(find.text('Flörtöz sorular'));
        await tester.pumpAndSettle();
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
          const SafetyScreen(),
          device: AtchaDevice.standard.withHeight(2000),
        );
        await tester.tap(find.text('Partnerle bağlantıyı kaldır'));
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
      await tester.scrollUntilVisible(
        find.text('Hesabımı sil').hitTestable(),
        300,
        scrollable: find.byType(Scrollable).first,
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
      await tester.scrollUntilVisible(
        find.text('Verilerimi indir'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verilerimi indir'));
      await tester.pump();
      await tester.pump();
      expect(kit.sharer.shared.single.$1, 'atcha-2026-10-02.json');
    });

    testWidgets(
      'profile controls are direct and notifications stay on Settings',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(
          tester,
          kit,
          const SettingsScreen(),
          device: AtchaDevice.standard.withHeight(2000),
        );
        expect(
          find.byKey(const ValueKey('settings-edit-name')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('settings-edit-photo')),
          findsOneWidget,
        );
        expect(find.text('Bildirimleri al'), findsOneWidget);
        expect(find.text('Bağlantıyı kaldır'), findsNothing);
      },
    );

    testWidgets('licenses open the licenses page', (tester) async {
      final kit = AccountKit();
      await pumpAccount(
        tester,
        kit,
        const SettingsScreen(),
        device: AtchaDevice.standard.withHeight(2000),
      );
      await tester.scrollUntilVisible(
        find.text('Lisanslar ve teşekkürler'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lisanslar ve teşekkürler'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('NotificationSettingsScreen', () {
    testWidgets('switches save; asking for permission registers the device', (
      tester,
    ) async {
      final kit = AccountKit();
      await pumpAccount(
        tester,
        kit,
        const NotificationSettingsScreen(),
        device: AtchaDevice.standard.withHeight(1400),
      );
      await tester.tap(find.text('Günlük hatırlatmalar'));
      await tester.pump();
      expect(kit.settings.prefs.gentleReminder, isFalse);
      await tester.tap(find.text('Bildirimlere izin ver'));
      await tester.pump();
      await tester.pump();
      expect(kit.push.requests, 1);
      expect(
        kit.rpcs.where((r) => r.$1 == 'register_device').single.$2['p_token'],
        'fcm-token-1234567890',
      );
      // The card follows the new permission.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Bu telefonda açık'), findsOneWidget);
    });

    testWidgets(
      'the reminder hour is a choice of four and saves; off hides it',
      (tester) async {
        final kit = AccountKit();
        await pumpAccount(
          tester,
          kit,
          const NotificationSettingsScreen(),
          device: AtchaDevice.standard.withHeight(1600),
        );
        expect(find.text('Hatırlatma saati'), findsOneWidget);
        for (final h in ['09.00', '13.00', '18.00', '20.00']) {
          expect(find.text(h), findsOneWidget);
        }
        expect(kit.settings.prefs.reminderHour, 20);
        await tester.tap(find.text('09.00'));
        await tester.pump();
        expect(kit.settings.prefs.reminderHour, 9);
        expect(kit.settings.prefs.toRow()['reminder_hour'], 9);
        await tester.tap(find.text('Günlük hatırlatmalar'));
        await tester.pump();
        expect(find.text('Hatırlatma saati'), findsNothing);
      },
    );

    testWidgets('denied: says where to turn it on; choices still save', (
      tester,
    ) async {
      final kit = AccountKit()..push.state = PushPermission.denied;
      await pumpAccount(
        tester,
        kit,
        const NotificationSettingsScreen(),
        device: AtchaDevice.standard.withHeight(1400),
      );
      expect(find.text('Bildirimler kapalı'), findsOneWidget);
      expect(find.text('Bildirimlere izin ver'), findsNothing);
      await tester.tap(find.text('Planlar ve önemli günler'));
      await tester.pump();
      expect(kit.settings.prefs.milestones, isFalse);
    });

    testWidgets('a failed save puts the switch back and says why', (
      tester,
    ) async {
      final kit = AccountKit()..push.state = PushPermission.granted;
      kit.settings.failure = const OfflineFailure();
      await pumpAccount(
        tester,
        kit,
        const NotificationSettingsScreen(),
        device: AtchaDevice.standard.withHeight(1400),
      );
      await tester.tap(find.text('Günlük hatırlatmalar'));
      await tester.pump();
      await tester.pump();
      expect(kit.settings.prefs, const NotificationPrefs());
      final tile = tester.widget<AtchaSwitchTile>(
        find.widgetWithText(AtchaSwitchTile, 'Günlük hatırlatmalar'),
      );
      expect(tile.value, isTrue);
    });
  });

  group('ProfileScreen', () {
    testWidgets(
      'a picked photo is processed, uploaded, and the session refreshed',
      (tester) async {
        final kit = AccountKit();
        kit.picker.next = [Uint8List.fromList(List.filled(64, 7))];
        await pumpAccount(tester, kit, const ProfileScreen());
        expect(find.text('Fotoğraf ekle'), findsOneWidget);
        expect(find.text('Fotoğrafı kaldır'), findsNothing);
        final fetches = kit.sessionRepo.fetchCount;
        await tester.tap(find.text('Fotoğraf ekle'));
        await tester.pump();
        await tester.pump();
        await tester.pump();
        expect(kit.avatars.uploaded, hasLength(1));
        expect(kit.sessionRepo.fetchCount, greaterThan(fetches));
        expect(kit.sessionRepo.snapshot!.avatarPath, kit.avatars.path);
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Fotoğrafı değiştir'), findsOneWidget);
        expect(find.text('Fotoğrafı kaldır'), findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
      },
    );

    testWidgets('an unreadable photo is explained and nothing is uploaded', (
      tester,
    ) async {
      final kit = AccountKit();
      kit.picker.next = [Uint8List.fromList(List.filled(64, 7))];
      kit.processor.problem = PhotoProblem.unreadable;
      await pumpAccount(tester, kit, const ProfileScreen());
      await tester.tap(find.text('Fotoğraf ekle'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Bu fotoğraf açılamadı. Başka bir tane dene.'),
        findsOneWidget,
      );
      expect(kit.avatars.uploaded, isEmpty);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('permission denied says how to allow it', (tester) async {
      final kit = AccountKit();
      kit.picker.denied = true;
      await pumpAccount(tester, kit, const ProfileScreen());
      await tester.tap(find.text('Fotoğraf ekle'));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('erişim izni yok'), findsOneWidget);
      expect(kit.avatars.uploaded, isEmpty);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a failed upload keeps the old state and says why', (
      tester,
    ) async {
      final kit = AccountKit();
      kit.picker.next = [Uint8List.fromList(List.filled(64, 7))];
      kit.avatars.failure = const OfflineFailure();
      await pumpAccount(tester, kit, const ProfileScreen());
      await tester.tap(find.text('Fotoğraf ekle'));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('Bağlantı yok'), findsOneWidget);
      expect(kit.sessionRepo.snapshot!.avatarPath, isNull);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('removing the photo asks, clears it and refreshes', (
      tester,
    ) async {
      final kit = AccountKit(
        session: SessionSnapshot.fromJson({
          ...TestSessions.connected().toJson(),
          'avatar_path': '${TestSessions.me}/avatar00000001.jpg',
        }),
      );
      kit.avatars.path = '${TestSessions.me}/avatar00000001.jpg';
      await pumpAccount(tester, kit, const ProfileScreen());
      await tester.tap(find.text('Fotoğrafı kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Fotoğrafın kaldırılsın mı?'), findsOneWidget);
      await tester.tap(find.text('Kaldır'));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(kit.avatars.path, isNull);
      expect(kit.sessionRepo.snapshot!.avatarPath, isNull);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Fotoğraf ekle'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('the name is edited here', (tester) async {
      final kit = AccountKit();
      await pumpAccount(tester, kit, const ProfileScreen());
      await tester.tap(find.text('Adın'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Selo');
      await tester.pump();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(kit.settings.names, ['Selo']);
    });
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
    }, tags: 'golden');

    testWidgets('settings dark', (tester) async {
      await pumpAccount(
        tester,
        AccountKit(),
        const SettingsScreen(),
        brightness: Brightness.dark,
        forGolden: true,
      );
      await golden('settings_dark');
    }, tags: 'golden');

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
    }, tags: 'golden');

    testWidgets('paywall, store unavailable', (tester) async {
      await pumpAccount(
        tester,
        AccountKit()..store.available = false,
        const PaywallScreen(),
        forGolden: true,
      );
      await golden('paywall_no_store');
    }, tags: 'golden');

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
    }, tags: 'golden');
  });
}
