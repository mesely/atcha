import 'package:flutter/foundation.dart';

/// The couple's Atcha+ access, decided by the server (`couple_access`).
enum AtchaAccess {
  /// A member's verified purchase. Always wins.
  paid,

  /// The newly linked couple's three days of full Atcha+.
  preview,

  /// Linked, not paid, preview over: one of Today, Keşfet locked.
  free,

  /// Not linked yet.
  solo;

  static AtchaAccess? parse(Object? v) {
    for (final a in values) {
      if (a.name == v) return a;
    }
    return null;
  }
}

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
    this.isPaid,
    this.access,
    this.previewStartedAt,
    this.previewExpiresAt,
  });

  factory Entitlement.fromJson(Map<String, Object?> json) => Entitlement(
    isPremium: json['is_premium'] == true,
    isPaid: json['is_paid'] as bool?,
    access: AtchaAccess.parse(json['access']),
    previewStartedAt: _time(json['preview_started_at']),
    previewExpiresAt: _time(json['preview_expires_at']),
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

  /// What the server reported, for the offline cache.
  Map<String, Object?> toJson() => {
    'is_premium': isPremium,
    'is_paid': isPaid,
    'access': access?.name,
    'preview_started_at': previewStartedAt?.toIso8601String(),
    'preview_expires_at': previewExpiresAt?.toIso8601String(),
    'purchased_by_me': purchasedByMe,
    'purchased_by_partner': purchasedByPartner,
    'product_id': productId,
    'platform': platform,
    'status': status,
    'expires_at': expiresAt?.toIso8601String(),
    'will_renew': willRenew,
  };

  /// A server older than 1.0.3 reports no access: premium means paid.
  bool get paid => isPaid ?? isPremium;

  /// In the three-day welcome access (and not paid).
  bool get inPreview => access == AtchaAccess.preview;

  /// On the free plan: Today's extra two and Keşfet are locked.
  bool get freePlan => access == AtchaAccess.free;

  final bool? isPaid;
  final AtchaAccess? access;
  final DateTime? previewStartedAt;
  final DateTime? previewExpiresAt;

  static DateTime? _time(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;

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
      other.willRenew == willRenew &&
      other.isPaid == isPaid &&
      other.access == access &&
      other.previewExpiresAt == previewExpiresAt &&
      other.previewStartedAt == previewStartedAt;

  @override
  int get hashCode => Object.hash(
    isPremium,
    purchasedByMe,
    purchasedByPartner,
    productId,
    status,
    expiresAt,
    willRenew,
    isPaid,
    access,
    previewExpiresAt,
    previewStartedAt,
  );
}
