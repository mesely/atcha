import 'package:flutter/foundation.dart';

/// Subscription products (App Store Connect / Play Console ids, see
/// docs/monetization.md and docs/release-1.0.2/billing-test-plan.md):
/// Atcha+ monthly and yearly. The server also still accepts the earlier
/// `atcha_premium_*` ids for purchases made before 1.0.2.
abstract final class PremiumProducts {
  static const monthly = 'atcha_plus_monthly';
  static const yearly = 'atcha_plus_yearly';
  static const all = {monthly, yearly};
}

/// A product as the store describes it. [price] is the store's localized
/// price string: the app never writes a price itself.
@immutable
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.price,
  });

  final String id;
  final String title;
  final String price;

  bool get isYearly => id == PremiumProducts.yearly;
}

enum StorePurchaseStatus { pending, purchased, restored, canceled, error }

/// A store transaction the app has to act on. [receipt] is what
/// `verify-purchase` needs (StoreKit 2 signed transaction / Play purchase
/// token); [platform] is `app_store` or `play_store`.
@immutable
class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.status,
    required this.platform,
    this.receipt,
    this.needsCompletion = false,
    this.handle,
  });

  final String productId;
  final StorePurchaseStatus status;
  final String platform;
  final String? receipt;

  /// The store waits for `completePurchase` (after server verification).
  final bool needsCompletion;

  /// The plugin's own object, handed back on completion.
  final Object? handle;
}

/// Why a purchase didn't make the couple premium (verify-purchase codes).
enum PurchaseProblem {
  /// The store is still processing (Ask to Buy, slow card).
  pending,

  /// This store account already belongs to another ATCHA user.
  receiptInUse,
  invalidReceipt,

  /// Store or server unreachable / not configured: try later.
  unavailable,
  unknown;

  static PurchaseProblem fromCode(Object? code) => switch (code) {
    'purchase_pending' => pending,
    'receipt_in_use' => receiptInUse,
    'invalid_receipt' || 'unknown_product' => invalidReceipt,
    'store_unavailable' ||
    'store_not_configured' ||
    'server_not_configured' => unavailable,
    _ => unknown,
  };
}

class PurchaseException implements Exception {
  const PurchaseException(this.problem);

  final PurchaseProblem problem;
}
