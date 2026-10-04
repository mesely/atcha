import 'package:flutter/foundation.dart';

enum CoupleStatus {
  solo,
  active,
  ended;

  static CoupleStatus parse(Object? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => CoupleStatus.solo);
}

@immutable
class Person {
  const Person({required this.id, required this.displayName, this.avatarPath});

  factory Person.fromJson(Map<String, Object?> json) => Person(
    id: json['id']! as String,
    displayName: (json['display_name'] as String?) ?? '',
    avatarPath: json['avatar_path'] as String?,
  );

  final String id;
  final String displayName;
  final String? avatarPath;

  /// First word of the display name: what notifications and copy use.
  String get firstName {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'display_name': displayName,
    'avatar_path': avatarPath,
  };
}

@immutable
class CoupleInfo {
  const CoupleInfo({
    required this.id,
    required this.status,
    required this.timezone,
    this.relationshipStart,
    this.connectedAt,
    this.longDistance = false,
    this.flirtyEnabled = false,
  });

  factory CoupleInfo.fromJson(Map<String, Object?> json) => CoupleInfo(
    id: json['id']! as String,
    status: CoupleStatus.parse(json['status']),
    timezone: (json['timezone'] as String?) ?? 'Europe/Istanbul',
    relationshipStart: _date(json['relationship_start']),
    connectedAt: _instant(json['connected_at']),
    longDistance: json['long_distance'] == true,
    flirtyEnabled: json['flirty_enabled'] == true,
  );

  final String id;
  final CoupleStatus status;
  final String timezone;
  final DateTime? relationshipStart;
  final DateTime? connectedAt;
  final bool longDistance;
  final bool flirtyEnabled;

  bool get isConnected => status == CoupleStatus.active;

  Map<String, Object?> toJson() => {
    'id': id,
    'status': status.name,
    'timezone': timezone,
    'relationship_start': relationshipStart?.toIso8601String(),
    'connected_at': connectedAt?.toIso8601String(),
    'long_distance': longDistance,
    'flirty_enabled': flirtyEnabled,
  };
}

@immutable
class PendingInvite {
  const PendingInvite({required this.code, required this.expiresAt});

  factory PendingInvite.fromJson(Map<String, Object?> json) => PendingInvite(
    code: json['code']! as String,
    expiresAt: _date(json['expires_at']) ?? DateTime.now(),
  );

  final String code;
  final DateTime expiresAt;

  Map<String, Object?> toJson() => {
    'code': code,
    'expires_at': expiresAt.toIso8601String(),
  };
}

/// The signed-in user's state as `get_session_state()` reports it. Drives
/// routing (welcome → onboarding → tabs) and supplies names to every screen.
@immutable
class SessionSnapshot {
  const SessionSnapshot({
    required this.userId,
    required this.displayName,
    required this.onboarded,
    required this.allowFlirty,
    this.avatarPath,
    this.couple,
    this.partner,
    this.pendingInvite,
  });

  factory SessionSnapshot.fromJson(Map<String, Object?> json) {
    Map<String, Object?>? obj(String key) =>
        (json[key] as Map?)?.cast<String, Object?>();
    final couple = obj('couple');
    final partner = obj('partner');
    final invite = obj('pending_invite');
    return SessionSnapshot(
      userId: json['user_id']! as String,
      displayName: (json['display_name'] as String?) ?? '',
      onboarded: json['onboarded'] == true,
      allowFlirty: json['allow_flirty'] == true,
      avatarPath: json['avatar_path'] as String?,
      couple: couple == null ? null : CoupleInfo.fromJson(couple),
      partner: partner == null ? null : Person.fromJson(partner),
      pendingInvite: invite == null ? null : PendingInvite.fromJson(invite),
    );
  }

  final String userId;
  final String displayName;
  final bool onboarded;
  final bool allowFlirty;

  /// Your own `profiles.avatar_path` (`<your id>/<name>.jpg`), if set.
  final String? avatarPath;
  final CoupleInfo? couple;
  final Person? partner;
  final PendingInvite? pendingInvite;

  Person get me =>
      Person(id: userId, displayName: displayName, avatarPath: avatarPath);
  bool get isConnected => couple?.isConnected == true && partner != null;

  Map<String, Object?> toJson() => {
    'user_id': userId,
    'display_name': displayName,
    'onboarded': onboarded,
    'allow_flirty': allowFlirty,
    'avatar_path': avatarPath,
    'couple': couple?.toJson(),
    'partner': partner?.toJson(),
    'pending_invite': pendingInvite?.toJson(),
  };
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// A timestamp, on this device's clock: `connected_at` 22:30 UTC is already
/// the next day in Istanbul, and day counts read the calendar day.
DateTime? _instant(Object? v) => _date(v)?.toLocal();
