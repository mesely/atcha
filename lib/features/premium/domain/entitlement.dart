import 'package:flutter/foundation.dart';

/// The couple's premium state as `my_entitlement()` reports it. Computed on
/// the server from verified store purchases; the app never decides this.
@immutable
class Entitlement {
  const Entitlement({
    required this.isPremium,
    this.purchasedByMe = false,
    this.purchasedByPartner = false,
    this.productId,
    this.platform,
    this.status,
    this.expiresAt,
    this.willRenew = false,
  });

  factory Entitlement.fromJson(Map<String, Object?> json) => Entitlement(
    isPremium: json['is_premium'] == true,
    purchasedByMe: json['purchased_by_me'] == true,
    purchasedByPartner: json['purchased_by_partner'] == true,
    productId: json['product_id'] as String?,
    platform: json['platform'] as String?,
    status: json['status'] as String?,
    expiresAt: json['expires_at'] is String
        ? DateTime.tryParse(json['expires_at']! as String)
        : null,
    willRenew: json['will_renew'] == true,
  );

  static const free = Entitlement(isPremium: false);

  final bool isPremium;
  final bool purchasedByMe;
  final bool purchasedByPartner;
  final String? productId;
  final String? platform;

  /// Granted by hand (private beta, support), not bought in a store: there
  /// is no store subscription to manage.
  bool get isManual => platform == 'manual';
  final String? status;
  final DateTime? expiresAt;
  final bool willRenew;

  @override
  bool operator ==(Object other) =>
      other is Entitlement &&
      other.isPremium == isPremium &&
      other.purchasedByMe == purchasedByMe &&
      other.purchasedByPartner == purchasedByPartner &&
      other.productId == productId &&
      other.status == status &&
      other.expiresAt == expiresAt &&
      other.willRenew == willRenew;

  @override
  int get hashCode => Object.hash(
    isPremium,
    purchasedByMe,
    purchasedByPartner,
    productId,
    status,
    expiresAt,
    willRenew,
  );
}
