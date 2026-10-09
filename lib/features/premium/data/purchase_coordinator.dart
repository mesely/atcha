import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../session/data/session_repository.dart';
import '../domain/entitlement.dart';
import '../domain/store.dart';
import 'entitlement_repository.dart';
import 'purchase_verifier.dart';
import 'store_gateway.dart';

/// What happened to one store transaction.
@immutable
sealed class PurchaseOutcome {
  const PurchaseOutcome(this.productId);
  final String productId;
}

/// The server verified it; [entitlement] is the couple's new state.
final class PurchaseVerified extends PurchaseOutcome {
  const PurchaseVerified(
    super.productId,
    this.entitlement, {
    this.restored = false,
  });
  final Entitlement entitlement;
  final bool restored;
}

final class PurchasePending extends PurchaseOutcome {
  const PurchasePending(super.productId);
}

final class PurchaseCanceled extends PurchaseOutcome {
  const PurchaseCanceled(super.productId);
}

final class PurchaseFailed extends PurchaseOutcome {
  const PurchaseFailed(super.productId, this.problem);
  final PurchaseProblem problem;
}

/// Handles every store transaction, wherever it comes from (a tap on the
/// paywall, a restore, a renewal or an Ask-to-Buy approval delivered at
/// launch): verify with the server, then — only after a 200 — complete it
/// with the store and refresh the entitlement. Never decides premium
/// itself.
class PurchaseCoordinator {
  PurchaseCoordinator(this._ref) {
    _sub = _ref
        .read(storeGatewayProvider)
        .purchases
        .listen((p) => unawaited(handle(p)), onError: (Object _) {});
    // Premium can change elsewhere (the partner subscribed, a renewal
    // lapsed): re-read it from the server whenever the app comes back.
    _lifecycle = AppLifecycleListener(
      onResume: () => _ref.invalidate(entitlementProvider),
    );
  }

  final Ref _ref;
  late final StreamSubscription<StorePurchase> _sub;
  late final AppLifecycleListener _lifecycle;
  final _outcomes = StreamController<PurchaseOutcome>.broadcast();

  /// Outcomes for whoever is showing the paywall.
  Stream<PurchaseOutcome> get outcomes => _outcomes.stream;

  void _emit(PurchaseOutcome o) {
    if (!_outcomes.isClosed) _outcomes.add(o);
  }

  void _track(AnalyticsEvent event, String productId) => unawaited(
    _ref
        .read(analyticsProvider)
        .track(event, props: {AnalyticsProp.productId: productId}),
  );

  @visibleForTesting
  Future<void> handle(StorePurchase p) async {
    final store = _ref.read(storeGatewayProvider);
    switch (p.status) {
      case StorePurchaseStatus.pending:
        _emit(PurchasePending(p.productId));
      case StorePurchaseStatus.canceled:
        _track(AnalyticsEvent.purchaseCancelled, p.productId);
        if (p.needsCompletion) await store.complete(p);
        _emit(PurchaseCanceled(p.productId));
      case StorePurchaseStatus.error:
        if (p.needsCompletion) await store.complete(p);
        _emit(PurchaseFailed(p.productId, PurchaseProblem.unknown));
      case StorePurchaseStatus.purchased || StorePurchaseStatus.restored:
        // A transaction delivered while signed out waits in the store
        // queue for the next launch with an account.
        // (Auth is known at once; the session snapshot may still be loading
        // when the store re-delivers transactions at launch.)
        if (_ref.read(sessionRepositoryProvider).currentUserId == null) return;
        try {
          final entitlement = await _ref
              .read(purchaseVerifierProvider)
              .verify(p);
          if (!entitlement.paid) {
            throw const PurchaseException(PurchaseProblem.unknown);
          }
          await store.complete(p);
          _ref.invalidate(entitlementProvider);
          final restored = p.status == StorePurchaseStatus.restored;
          _track(
            restored
                ? AnalyticsEvent.purchaseRestored
                : AnalyticsEvent.purchaseCompleted,
            p.productId,
          );
          _emit(PurchaseVerified(p.productId, entitlement, restored: restored));
        } on PurchaseException catch (e) {
          // Not completed: the store re-delivers it, and a later
          // verification (store back up, account sorted out) can succeed.
          _emit(PurchaseFailed(p.productId, e.problem));
        }
    }
  }

  void dispose() {
    _lifecycle.dispose();
    unawaited(_sub.cancel());
    unawaited(_outcomes.close());
  }
}

final purchaseCoordinatorProvider = Provider<PurchaseCoordinator>((ref) {
  final c = PurchaseCoordinator(ref);
  ref.onDispose(c.dispose);
  return c;
});
