import 'package:atcha/design/art/art.dart';
import 'package:atcha/features/couple/presentation/connected_moment.dart';
import 'package:atcha/features/couple/presentation/widgets/pair_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/flow_test_kit.dart';

void main() {
  group('ConnectedMomentGate', () {
    test('the first claim per couple wins, and it is remembered', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final gate = ConnectedMomentGate(prefs);
      expect(gate.seen('c-1'), isFalse);
      expect(gate.claim('c-1'), isTrue);
      expect(gate.claim('c-1'), isFalse);
      expect(gate.claim('c-2'), isTrue, reason: 'per couple');

      // Another launch reads the same storage.
      expect(ConnectedMomentGate(prefs).seen('c-1'), isTrue);
    });
  });

  group('PartnerConnectedMoment', () {
    late int haptics;

    setUp(() => haptics = 0);

    Future<void> pumpMoment(
      WidgetTester tester, {
      required bool reduceMotion,
    }) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics++;
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpFlow(
        tester,
        const PartnerConnectedScreen(),
        FlowFakes(session: FlowSessions.justConnected()),
        reduceMotion: reduceMotion,
        pumpFor: Duration.zero,
      );
    }

    double together(WidgetTester tester) =>
        tester.widget<PairMark>(find.byType(PairMark)).together;

    testWidgets('the forms arrive, one haptic tap lands, the words follow', (
      tester,
    ) async {
      // The bespoke arrival (#1/2) scales in where the circles used to meet;
      // the initials under it are already joined.
      double artOpacity() => tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(LoveFigure),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      await pumpMoment(tester, reduceMotion: false);
      expect(artOpacity(), lessThan(0.2));
      expect(together(tester), 1);
      expect(haptics, 0);

      await tester.pump(PartnerConnectedMoment.sequence * 0.6);
      expect(haptics, 1, reason: 'at the meeting point');
      await tester.pump(PartnerConnectedMoment.sequence * 0.2);
      expect(artOpacity(), 1);

      await tester.pump(PartnerConnectedMoment.sequence);
      expect(haptics, 1, reason: 'only once');
      expect(find.text('Bağlandınız.'), findsOneWidget);
      expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);
      expect(find.text('1 EKİM 2026'), findsOneWidget);
      expect(find.bySemanticsLabel('Selman ve Hilal'), findsOneWidget);
    });

    testWidgets('reduced motion: already together, a short crossfade', (
      tester,
    ) async {
      await pumpMoment(tester, reduceMotion: true);
      expect(together(tester), 1, reason: 'no travel');
      await tester.pump(const Duration(milliseconds: 150));
      expect(haptics, 1);
      expect(find.text('Bağlandınız.'), findsOneWidget);
    });
  });
}
