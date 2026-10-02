import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../domain/store.dart';

/// The App Store / Google Play, as the paywall needs them. Prices come from
/// here; entitlement never does (the server decides after verification).
abstract interface class StoreGateway {
  /// False on platforms or devices without a store (web, emulators).
  Future<bool> isAvailable();

  /// Products found in the store, cheapest period first.
  Future<List<StoreProduct>> products();

  /// Every transaction update (new, restored, pending, failed).
  Stream<StorePurchase> get purchases;

  Future<void> buy(String productId);

  Future<void> restore();

  /// Tells the store the purchase was delivered. Only after the server
  /// verified it.
  Future<void> complete(StorePurchase purchase);
}

class InAppPurchaseStoreGateway implements StoreGateway {
  InAppPurchaseStoreGateway([InAppPurchase? store]) : _storeOverride = store;

  final InAppPurchase? _storeOverride;
  InAppPurchase get _store => _storeOverride ?? InAppPurchase.instance;
  final _details = <String, ProductDetails>{};

  static String get _platform =>
      defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS
      ? 'app_store'
      : 'play_store';

  /// The real host OS (flutter test reports Android as the target
  /// platform, but there is no store behind it).
  static bool get _supported =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid || Platform.isMacOS);

  @override
  Future<bool> isAvailable() async {
    if (!_supported) return false;
    try {
      return await _store.isAvailable();
    } on Object {
      return false;
    }
  }

  @override
  Future<List<StoreProduct>> products() async {
    if (!await isAvailable()) return const [];
    final response = await _store.queryProductDetails(PremiumProducts.all);
    for (final d in response.productDetails) {
      _details[d.id] = d;
    }
    final list = [
      for (final d in response.productDetails)
        StoreProduct(id: d.id, title: d.title, price: d.price),
    ]..sort((a, b) => (a.isYearly ? 1 : 0).compareTo(b.isYearly ? 1 : 0));
    return list;
  }

  @override
  Stream<StorePurchase> get purchases {
    if (!_supported) return const Stream.empty();
    return _store.purchaseStream.expand(
      (list) => [
        for (final p in list)
          StorePurchase(
            productId: p.productID,
            status: switch (p.status) {
              PurchaseStatus.pending => StorePurchaseStatus.pending,
              PurchaseStatus.purchased => StorePurchaseStatus.purchased,
              PurchaseStatus.restored => StorePurchaseStatus.restored,
              PurchaseStatus.canceled => StorePurchaseStatus.canceled,
              PurchaseStatus.error => StorePurchaseStatus.error,
            },
            platform: _platform,
            receipt: p.verificationData.serverVerificationData,
            needsCompletion: p.pendingCompletePurchase,
            handle: p,
          ),
      ],
    );
  }

  @override
  Future<void> buy(String productId) async {
    var details = _details[productId];
    if (details == null) {
      await products();
      details = _details[productId];
    }
    if (details == null) {
      throw const PurchaseException(PurchaseProblem.unavailable);
    }
    // Subscriptions are bought as non-consumables.
    await _store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: details),
    );
  }

  @override
  Future<void> restore() => _store.restorePurchases();

  @override
  Future<void> complete(StorePurchase purchase) async {
    final handle = purchase.handle;
    if (handle is PurchaseDetails && handle.pendingCompletePurchase) {
      await _store.completePurchase(handle);
    }
  }
}

final storeGatewayProvider = Provider<StoreGateway>(
  (ref) => InAppPurchaseStoreGateway(),
);
