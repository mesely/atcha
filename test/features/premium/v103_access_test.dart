import 'dart:convert';

import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/account_test.dart' show AccountKit;

class _OfflineEntitlement implements EntitlementRepository {
  @override
  Future<Entitlement> fetch() async => throw const OfflineFailure();
}

void main() {
  test('server preview differs from paid and round-trips dates', () {
    final e = Entitlement.fromJson(const {
      'is_premium': true,
      'is_paid': false,
      'access': 'preview',
      'preview_started_at': '2026-10-09T00:00:00Z',
      'preview_expires_at': '2026-10-12T00:00:00Z',
    });
    expect(e.paid, false);
    expect(e.inPreview, true);
    expect(Entitlement.fromJson(e.toJson()), e);
    expect(
      const Entitlement(isPremium: true).paid,
      true,
      reason: 'older server compatibility',
    );
  });
  test('cache is optional, scoped to couple, and used only offline', () async {
    final kit = AccountKit(
      entitlement: const Entitlement(
        isPremium: true,
        access: AtchaAccess.paid,
        isPaid: true,
      ),
    );
    final c = await kit.container();
    expect(
      (await c.read(entitlementProvider.future)).paid,
      true,
      reason: 'no cache instance intentionally injected',
    );
    SharedPreferences.setMockInitialValues({
      'entitlement:${kit.sessionRepo.snapshot!.userId}:different-couple':
          jsonEncode({'is_premium': true}),
    });
    final prefs = await SharedPreferences.getInstance();
    final off = ProviderContainer(
      overrides: [
        ...((await kit.overrides()).where(
          (override) => override.origin != entitlementRepositoryProvider,
        )),
        cachePreferencesProvider.overrideWithValue(prefs),
        entitlementRepositoryProvider.overrideWithValue(_OfflineEntitlement()),
      ],
      retry: (_, _) => null,
    );
    addTearDown(off.dispose);
    off.listen(sessionProvider, (_, _) {});
    for (var i = 0; i < 50 && off.read(sessionProvider).value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(off.read(sessionProvider).value, isNotNull);
    await expectLater(
      off.read(entitlementProvider.future),
      throwsA(isA<OfflineFailure>()),
    );
  });
}
