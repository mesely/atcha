// What the first seconds of the app ask the server: a refreshed session must
// not ask for Atcha+ again, and the week's numbers (only the home-screen
// widgets need them at start) wait until the app has started.
import 'package:atcha/features/home_widget/widget_sync.dart';
import 'package:atcha/features/inbox/presentation/inbox_providers.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/today/presentation/today_controller.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';

class _Session extends SessionController {
  @override
  Future<SessionSnapshot?> build() async => TestSessions.connected();
  void replace(SessionSnapshot? snapshot) => state = AsyncData(snapshot);
}

class _CountingEntitlements implements EntitlementRepository {
  int fetches = 0;
  @override
  Future<Entitlement> fetch() async {
    fetches++;
    return Entitlement.free;
  }
}

Future<void> _flush() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a refreshed session does not ask for Atcha+ again', () async {
    final repo = _CountingEntitlements();
    final c = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(_Session.new),
        entitlementRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(c.dispose);
    c.listen(entitlementProvider, (_, _) {});
    await _flush();
    expect(repo.fetches, 1);

    // The same person, the same couple, a new name: Today's session refresh.
    final next = TestSessions.connected();
    (c.read(sessionProvider.notifier) as _Session).replace(
      SessionSnapshot(
        userId: next.userId,
        displayName: 'Selman Y.',
        onboarded: next.onboarded,
        allowFlirty: next.allowFlirty,
        couple: next.couple,
        partner: next.partner,
      ),
    );
    await _flush();
    expect(repo.fetches, 1, reason: 'a new name is not a new entitlement');

    // Another couple is.
    (c.read(sessionProvider.notifier) as _Session).replace(TestSessions.solo());
    await _flush();
    expect(repo.fetches, 2);
  });

  test('the week is not asked for while the app starts', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    var weeks = 0;
    final c = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(_Session.new),
        weeklyOverviewProvider.overrideWith((ref) async {
          weeks++;
          return null;
        }),
        todayControllerProvider.overrideWith(_PendingToday.new),
        inboxProvider.overrideWith((ref) async => []),
      ],
    );
    addTearDown(c.dispose);
    c.listen(widgetSyncProvider, (_, _) {});
    await _flush();
    expect(weeks, 0, reason: 'Today asks first; the week waits for 8 s');
  });
}

class _PendingToday extends TodayController {
  @override
  Future<TodayView> build() => Future.any([]);
}
