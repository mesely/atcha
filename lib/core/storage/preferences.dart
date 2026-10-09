import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loaded once in `main` and injected, so reads are synchronous everywhere.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider must be overridden'),
);

/// Optional persistence for caches. Tests may intentionally omit storage.
/// Production injects the same initialized instance as the required provider.
final cachePreferencesProvider = Provider<SharedPreferences?>((ref) => null);
