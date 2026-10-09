import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:atcha/features/premium/data/purchase_verifier.dart';
import 'package:atcha/features/premium/data/store_gateway.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/premium/domain/store.dart';
import 'package:atcha/features/settings/data/export_sharer.dart';
import 'package:atcha/features/settings/data/settings_repository.dart';
import 'package:atcha/features/settings/domain/notification_prefs.dart';

/// A store with scripted products; [emit] plays a transaction update.
class FakeStoreGateway implements StoreGateway {
  FakeStoreGateway({this.available = true, List<StoreProduct>? products})
    : _products =
          products ??
          const [
            StoreProduct(
              id: PremiumProducts.monthly,
              title: 'Aylık',
              price: '49,99 TL',
            ),
            StoreProduct(
              id: PremiumProducts.yearly,
              title: 'Yıllık',
              price: '399,99 TL',
            ),
          ];

  bool available;
  final List<StoreProduct> _products;
  final _updates = StreamController<StorePurchase>.broadcast();
  final bought = <String>[];
  final completed = <String>[];
  int restores = 0;

  void emit(StorePurchase p) => _updates.add(p);

  @override
  Future<bool> isAvailable() async => available;

  /// When set, [products] waits for it (prices loading).
  Completer<void>? productsGate;

  @override
  Future<List<StoreProduct>> products() async {
    await productsGate?.future;
    return available ? _products : [];
  }

  @override
  Stream<StorePurchase> get purchases => _updates.stream;

  @override
  Future<void> buy(String productId) async => bought.add(productId);

  @override
  Future<void> restore() async => restores++;

  @override
  Future<void> complete(StorePurchase purchase) async =>
      completed.add(purchase.productId);
}

class FakePurchaseVerifier implements PurchaseVerifier {
  Entitlement result = const Entitlement(
    isPremium: true,
    purchasedByMe: true,
    status: 'active',
    willRenew: true,
  );
  PurchaseProblem? problem;
  final verified = <StorePurchase>[];

  @override
  Future<Entitlement> verify(StorePurchase purchase) async {
    verified.add(purchase);
    final p = problem;
    if (p != null) throw PurchaseException(p);
    return result;
  }
}

class FakeSettingsRepository implements SettingsRepository {
  NotificationPrefs prefs = const NotificationPrefs();
  bool mutualAfterConsent = false;
  final consents = <bool>[];
  final names = <String>[];
  final coupleUpdates = <Map<String, Object?>>[];
  int leaves = 0;
  int deletes = 0;
  int exports = 0;
  AppFailure? failure;

  void _maybeFail() {
    final f = failure;
    if (f != null) throw f;
  }

  @override
  Future<NotificationPrefs> fetchNotificationPrefs() async => prefs;

  @override
  Future<void> saveNotificationPrefs(NotificationPrefs next) async {
    _maybeFail();
    prefs = next;
  }

  @override
  Future<bool> setFlirtyConsent({required bool allow}) async {
    _maybeFail();
    consents.add(allow);
    return allow && mutualAfterConsent;
  }

  @override
  Future<void> updateDisplayName(String name) async => names.add(name);

  @override
  Future<void> updateCouple(
    String coupleId, {
    DateTime? relationshipStart,
    bool clearRelationshipStart = false,
    bool? longDistance,
  }) async => coupleUpdates.add({
    'start': relationshipStart,
    'longDistance': longDistance,
  });

  @override
  Future<void> leaveCouple() async {
    _maybeFail();
    leaves++;
  }

  @override
  Future<String> exportData() async {
    exports++;
    return '{"answers": []}';
  }

  @override
  Future<void> deleteAccount() async {
    _maybeFail();
    deletes++;
  }
}

class FakeExportSharer implements ExportSharer {
  final shared = <(String, String)>[];

  @override
  Future<void> shareJson(
    String fileName,
    String json, {
    Object? origin,
  }) async => shared.add((fileName, json));
}

class FakePushService implements PushService {
  FakePushService([this.state = PushPermission.notDetermined]);

  PushPermission state;
  PushPermission afterRequest = PushPermission.granted;
  String? tokenValue = 'fcm-token-1234567890';
  int requests = 0;
  final tapsController = StreamController<PushTap>.broadcast();

  /// The notification that launched the app, if any.
  PushTap? initial;

  @override
  Future<PushPermission> permission() async => state;

  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    return state = afterRequest;
  }

  @override
  Future<String?> token() async =>
      state == PushPermission.granted ? tokenValue : null;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushTap> get taps => tapsController.stream;

  @override
  Future<PushTap?> initialTap() async => initial;

  @override
  String get platform => 'ios';
}
