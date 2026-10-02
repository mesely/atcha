import 'support/screens.dart';

/// The paywall: store prices, no store, already premium, and every
/// purchase outcome.
void main() {
  StorePurchase purchase(StorePurchaseStatus status) => StorePurchase(
    productId: PremiumProducts.yearly,
    status: status,
    platform: 'app_store',
    receipt: 'signed-transaction',
    needsCompletion: true,
  );

  final paywall = Routes.premium(source: 'pack');

  surface('premium', () {
    shot(
      'store_available',
      note: 'Free couple, store prices loaded, monthly preselected.',
      world: ScreenWorld.couple,
      at: paywall,
    );

    shot(
      'store_available_full',
      note: 'The whole paywall.',
      world: ScreenWorld.couple,
      at: paywall,
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'yearly_selected',
      note: 'The yearly plan picked.',
      world: ScreenWorld.couple,
      at: paywall,
      act: (s) => s.tapText(s.t.premiumYearly),
    );

    shot(
      'store_unavailable',
      note: 'No store on this device: honest, no invented price.',
      world: () => ScreenWorld.couple()..store.available = false,
      at: paywall,
    );

    shot(
      'active_mine',
      note: 'Premium, bought by you: renewal date, manage.',
      world: () => ScreenWorld.couple()..premium(),
      at: Routes.premium(source: 'settings'),
    );

    shot(
      'active_partner',
      note: 'Premium, bought by Emre for both.',
      world: () => ScreenWorld.couple()..premium(byPartner: true),
      at: Routes.premium(source: 'settings'),
    );

    shot(
      'purchase_in_progress',
      note: 'Continue tapped; waiting for the store.',
      world: ScreenWorld.couple,
      at: paywall,
      act: (s) => s.tapText(s.t.premiumContinue, last: true, settle: false),
    );

    shot(
      'purchase_pending',
      note: 'The store reports a pending payment (Ask to Buy).',
      world: ScreenWorld.couple,
      at: paywall,
      act: (s) async {
        s.world.store.emit(purchase(StorePurchaseStatus.pending));
        await s.settle();
      },
    );

    shot(
      'purchase_error',
      note: 'The server refused the receipt (used by another account).',
      world: () =>
          ScreenWorld.couple()..verifier.problem = PurchaseProblem.receiptInUse,
      at: paywall,
      act: (s) async {
        s.world.store.emit(purchase(StorePurchaseStatus.purchased));
        await s.settle();
      },
    );

    shot(
      'restore_nothing_found',
      note: 'Restore found no purchase (after the 8 s store silence).',
      world: ScreenWorld.couple,
      at: paywall,
      act: (s) async {
        await s.tapText(s.t.premiumRestore, settle: false);
        await s.pump(const Duration(seconds: 9));
        await s.settle();
      },
    );

    shot(
      'purchase_success',
      note: 'Verified: premium on, welcome toast.',
      world: ScreenWorld.couple,
      at: paywall,
      act: (s) async {
        s.world.entitlement.entitlement = s.world.verifier.result;
        s.world.store.emit(purchase(StorePurchaseStatus.purchased));
        await s.pump();
        await s.pump(const Duration(milliseconds: 1400));
      },
    );
  });
}
