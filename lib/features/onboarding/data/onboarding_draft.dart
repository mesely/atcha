import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';

/// Which half of the connect step opens first.
enum ConnectMode { invite, enter }

/// Onboarding answers so far. Persisted on every change so a trip to the
/// mail app, a rotation or a process kill never costs the user their input.
@immutable
class OnboardingDraft {
  const OnboardingDraft({
    this.step = 0,
    this.name = '',
    this.nameSaved = false,
    this.relationshipStart,
    this.longDistance = false,
  });

  factory OnboardingDraft.fromJson(Map<String, Object?> json) =>
      OnboardingDraft(
        step: (json['step'] as num?)?.toInt() ?? 0,
        name: (json['name'] as String?) ?? '',
        nameSaved: json['name_saved'] == true,
        relationshipStart: switch (json['start']) {
          final String s => DateTime.tryParse(s),
          _ => null,
        },
        longDistance: json['long_distance'] == true,
      );

  final int step;
  final String name;

  /// [name] already reached `profiles.display_name`.
  final bool nameSaved;
  final DateTime? relationshipStart;
  final bool longDistance;

  OnboardingDraft copyWith({
    int? step,
    String? name,
    bool? nameSaved,
    DateTime? relationshipStart,
    bool clearRelationshipStart = false,
    bool? longDistance,
  }) => OnboardingDraft(
    step: step ?? this.step,
    name: name ?? this.name,
    nameSaved: nameSaved ?? this.nameSaved,
    relationshipStart: clearRelationshipStart
        ? null
        : relationshipStart ?? this.relationshipStart,
    longDistance: longDistance ?? this.longDistance,
  );

  Map<String, Object?> toJson() => {
    'step': step,
    'name': name,
    'name_saved': nameSaved,
    'start': relationshipStart?.toIso8601String(),
    'long_distance': longDistance,
  };
}

/// Device-local onboarding state: the draft (per user) and the connect
/// intent chosen on the welcome screen ("Davet kodum var").
class OnboardingStore {
  OnboardingStore(this._prefs);

  final SharedPreferences _prefs;

  static const _draftKey = 'onboarding.draft.v1';
  static const _intentKey = 'onboarding.connect_intent';

  OnboardingDraft? loadDraft(String userId) {
    final raw = _prefs.getString(_draftKey);
    if (raw == null) return null;
    try {
      final json = (jsonDecode(raw) as Map).cast<String, Object?>();
      if (json['user'] != userId) return null;
      return OnboardingDraft.fromJson(
        (json['draft']! as Map).cast<String, Object?>(),
      );
    } on Object {
      return null;
    }
  }

  Future<void> saveDraft(String userId, OnboardingDraft draft) =>
      _prefs.setString(
        _draftKey,
        jsonEncode({'user': userId, 'draft': draft.toJson()}),
      );

  Future<void> clearDraft() => _prefs.remove(_draftKey);

  ConnectMode? get connectIntent =>
      _prefs.getString(_intentKey) == ConnectMode.enter.name
      ? ConnectMode.enter
      : null;

  Future<void> setConnectIntent(ConnectMode? mode) => mode == null
      ? _prefs.remove(_intentKey)
      : _prefs.setString(_intentKey, mode.name);
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (ref) => OnboardingStore(ref.watch(sharedPreferencesProvider)),
);
