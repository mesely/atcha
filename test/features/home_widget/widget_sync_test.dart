import 'package:atcha/app/theme_choice.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/design/tokens.dart';
import 'package:atcha/features/home_widget/widget_snapshot.dart';
import 'package:atcha/features/home_widget/widget_sync.dart';
import 'package:atcha/features/inbox/presentation/inbox_providers.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_controller.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_session_repository.dart';

class _Session extends SessionController {
  @override
  Future<SessionSnapshot?> build() async => TestSessions.connected();
  void replace(SessionSnapshot? snapshot) => state = AsyncData(snapshot);
}

class _Today extends TodayController {
  @override
  Future<TodayView> build() async => const TodayView(
    payload: TodayPayload(
      raw: {},
      item: null,
      openCount: 0,
      answers: [],
      reactions: [],
    ),
  );
}

class _Store implements WidgetStore {
  final snapshots = <AtchaWidgetSnapshot>[];
  final labels = <Map<String, String>?>[];
  @override
  Future<void> write(
    AtchaWidgetSnapshot snapshot, {
    Map<String, String>? labels,
  }) async {
    snapshots.add(snapshot);
    this.labels.add(labels);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'unlink and sign-out clear metadata without resetting theme/privacy',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({
        themeChoiceKey: AtchaThemeVariant.yellow.key,
      });
      final store = _Store();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          sessionProvider.overrideWith(_Session.new),
          weeklyOverviewProvider.overrideWith((ref) async => null),
          todayControllerProvider.overrideWith(_Today.new),
          inboxProvider.overrideWith((ref) async => []),
          widgetStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(c.dispose);
      c.listen(widgetSyncProvider, (_, _) {});
      Future<void> flush() async {
        for (var i = 0; i < 20; i++) {
          await Future<void>.delayed(Duration.zero);
        }
      }

      await flush();
      expect(
        store.snapshots.last.coupleId,
        TestSessions.connected().couple!.id,
      );
      expect(store.snapshots.last.partnerName, 'Hilal');
      c.read(widgetShowNamesProvider.notifier).set(false);
      (c.read(sessionProvider.notifier) as _Session).replace(
        TestSessions.solo(),
      );
      await flush();
      final unlinked = store.snapshots.last;
      expect(unlinked.coupleId, isNull);
      expect(unlinked.partnerName, '');
      expect(unlinked.targetId, isNull);
      expect(unlinked.states, ['open', 'open', 'open']);
      expect(unlinked.theme, 'sun');
      expect(unlinked.showNames, isFalse);
      (c.read(sessionProvider.notifier) as _Session).replace(null);
      await flush();
      expect(store.snapshots.last.coupleId, isNull);
      expect(store.snapshots.last.theme, 'sun');
      expect(store.snapshots.last.showNames, isFalse);
    },
  );
}
