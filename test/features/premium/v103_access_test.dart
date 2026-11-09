import 'dart:async';
import 'dart:convert';

import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/play/presentation/hub/bond_blocks.dart';
import 'package:atcha/features/play/presentation/hub/explore_blocks.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/data/purchase_coordinator.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/premium/domain/store.dart';
import 'package:atcha/features/premium/presentation/paywall_screen.dart';
import 'package:atcha/features/premium/presentation/widgets/atcha_plus_pill.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/daily_question_invitation.dart';
import 'package:atcha/features/today/presentation/widgets/today_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import '../settings/account_test.dart' show AccountKit, pumpAccount;
import '../today/today_menu_test.dart' show rounds;

class _OfflineEntitlement implements EntitlementRepository {
  @override
  Future<Entitlement> fetch() async => throw const OfflineFailure();
}

void main() {
  test('access payload persists exactly, including a free game first', () {
    final base = Fixtures.todayPayload().toJson();
    final doc = {
      ...base,
      'today': {
        ...(base['today'] as Map),
        'access': const {
          'state': 'free',
          'order': ['game', 'question', 'quiz'],
          'free_slot': 'game',
          'locked': ['question', 'quiz'],
        },
      },
    };
    final parsed = TodayPayload.fromJson(doc);
    expect(parsed.locked('question'), true);
    expect(parsed.locked('game'), false);
    expect(TodayPayload.fromJson(parsed.toJson()).access!.order, [
      'game',
      'question',
      'quiz',
    ]);
    expect(Fixtures.todayPayload().locked('question'), false);
  });
  test('server preview differs from paid and round-trips dates', () {
    final e = Entitlement.fromJson(const {
      'is_premium': true,
      'is_paid': false,
      'access': 'preview',
      'preview_started_at': '2026-10-09T00:00:00Z',
      'preview_expires_at': '2026-10-12T00:00:00Z',
    });
    expect(e.paid, false);
    expect(e.inPreview, true);
    expect(Entitlement.fromJson(e.toJson()), e);
    expect(
      const Entitlement(isPremium: true).paid,
      true,
      reason: 'older server compatibility',
    );
  });
  test('cache is optional, scoped to couple, and used only offline', () async {
    final kit = AccountKit(
      entitlement: const Entitlement(
        isPremium: true,
        access: AtchaAccess.paid,
        isPaid: true,
      ),
    );
    final c = await kit.container();
    expect(
      (await c.read(entitlementProvider.future)).paid,
      true,
      reason: 'no cache instance intentionally injected',
    );
    SharedPreferences.setMockInitialValues({
      'entitlement:${kit.sessionRepo.snapshot!.userId}:different-couple':
          jsonEncode({'is_premium': true}),
    });
    final prefs = await SharedPreferences.getInstance();
    final off = ProviderContainer(
      overrides: [
        ...((await kit.overrides()).where(
          (override) => override.origin != entitlementRepositoryProvider,
        )),
        cachePreferencesProvider.overrideWithValue(prefs),
        entitlementRepositoryProvider.overrideWithValue(_OfflineEntitlement()),
      ],
      retry: (_, _) => null,
    );
    addTearDown(off.dispose);
    off.listen(sessionProvider, (_, _) {});
    for (var i = 0; i < 50 && off.read(sessionProvider).value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(off.read(sessionProvider).value, isNotNull);
    await expectLater(
      off.read(entitlementProvider.future),
      throwsA(isA<OfflineFailure>()),
    );
  });
  for (final variant in AtchaThemeVariant.values) {
    testWidgets(
      'locked question remains visible, actionable, accessible in $variant',
      (tester) async {
        var taps = 0;
        await pumpScreen(
          tester,
          DailyQuestionInvitation(
            prompt: 'Birlikte ne deneyelim?',
            status: 'Cevapla',
            locked: true,
            onPressed: () => taps++,
          ),
          variant: variant,
          textScale: 2,
        );
        expect(find.text('Birlikte ne deneyelim?'), findsOneWidget);
        expect(find.byType(AtchaPlusPill), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('Atcha\\+ gerektirir')),
          findsOneWidget,
        );
        await tester.tap(find.byType(DailyQuestionInvitation));
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'Today on an older server\'s free plan (game open, question and quiz '
    'closed): the path says what is closed, the open game stays one tap away',
    (tester) async {
      final raw = Fixtures.todayPayload().toJson();
      final payload = TodayPayload.fromJson({
        ...raw,
        'today': {
          ...(raw['today'] as Map),
          'rounds': rounds(),
          'access': const {
            'state': 'free',
            'order': ['game', 'question', 'quiz'],
            'free_slot': 'game',
            'locked': ['question', 'quiz'],
          },
        },
      });
      final env = RitualEnv(today: FakeTodayRepository(payload: payload));
      await env.init();
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      // Closed steps are still themselves (named, marked Atcha+), never an
      // empty placeholder; the one action says why it asks for Atcha+.
      final steps = tester
          .widget<TodayFlowCard>(find.byType(TodayFlowCard))
          .steps;
      expect([for (final s in steps) s.locked], [true, true, false]);
      // The one action says why: the next open step needs Atcha+.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-flow-cta')),
          matching: find.text('Atcha+ ile açılır'),
        ),
        findsOne,
      );
      // The open game is the encore row, without a lock.
      final game = find.byKey(const ValueKey('today-row-game'));
      expect(game, findsOne);
      expect(
        find.descendant(of: game, matching: find.textContaining('Atcha+')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('free Explore marks visible families; paid keeps them open', (
    tester,
  ) async {
    final kit = PlayKit();
    kit.entitlement.entitlement = const Entitlement(
      isPremium: false,
      access: AtchaAccess.free,
      isPaid: false,
    );
    await pumpPlay(tester, kit, const PlayScreen());
    expect(find.byType(FamilyRow), findsWidgets);
    expect(tester.widget<FamilyRow>(find.byType(FamilyRow).first).locked, true);
    expect(find.text('Keşfet, Atcha+ ile açılıyor'), findsOneWidget);
    kit.entitlement.entitlement = const Entitlement(
      isPremium: true,
      access: AtchaAccess.paid,
      isPaid: true,
    );
    final c = ProviderScope.containerOf(
      tester.element(find.byType(PlayScreen)),
    );
    c.invalidate(entitlementProvider);
    await tester.pump();
    await tester.pump();
    // Paid: the next-step card leads and nothing below is locked.
    expect(find.byType(BondHero), findsOneWidget);
    expect(
      tester
          .widgetList<FamilyRow>(find.byType(FamilyRow))
          .every((r) => !r.locked),
      isTrue,
    );
  });
  testWidgets(
    'preview still offers purchase; duplicate verified events return only once',
    (tester) async {
      final kit = AccountKit(
        entitlement: const Entitlement(
          isPremium: true,
          isPaid: false,
          access: AtchaAccess.preview,
        ),
      );
      await pumpAccount(tester, kit, const SizedBox(key: ValueKey('origin')));
      final ctx = tester.element(find.byKey(const ValueKey('origin')));
      final nav = Navigator.of(ctx);
      final ownerContainer = ProviderScope.containerOf(ctx);
      var returns = 0;
      unawaited(
        nav
            .push<bool>(
              MaterialPageRoute(
                builder: (_) => UncontrolledProviderScope(
                  container: ownerContainer,
                  child: const PaywallScreen(returnOnSuccess: true),
                ),
              ),
            )
            .then((result) {
              if (result == true) returns++;
            }),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Tanışma erişimi açık'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('premium_selected_plan')),
        findsOneWidget,
      );
      final c = ProviderScope.containerOf(
        tester.element(find.byType(PaywallScreen)),
      );
      final coordinator = c.read(purchaseCoordinatorProvider);
      const transaction = StorePurchase(
        productId: PremiumProducts.yearly,
        status: StorePurchaseStatus.purchased,
        platform: 'play_store',
        receipt: 'verified-test-receipt',
      );
      await coordinator.handle(transaction);
      await coordinator.handle(transaction);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(returns, 1);
      expect(find.byType(PaywallScreen), findsNothing);
    },
  );
}
