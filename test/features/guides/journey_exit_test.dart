// A spoken journey from the setup to the two answers side by side, and every
// way out of it: back to where it was opened, else Birlikte's journeys (or
// Bugün for the day's journey). Never the old journeys page.
import 'package:atcha/app/router.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/guides/presentation/guide_session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/presentation/widgets/hearts_rank.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/play_showcase.dart';
import '../../fakes/spoken_guides.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

const _activity = 'guide-act-1';
const _session = '/guides/session/$_activity';

/// The showcase with "Aynada sen" started: [mine] / [partner] are the answer
/// positions each of you answered (2: hearts, 3: words).
PlayKit _kit({
  Set<int> mine = const {},
  Set<int> partner = const {},
  String? dailySlot,
}) {
  final kit = PlayKit.showcase();
  final session = SpokenGuides.session(
    SpokenGuides.mirror,
    mine: mine,
    partner: partner,
    opened: mine.intersection(partner),
    dailySlot: dailySlot,
  );
  kit.guides!.sessions[_activity] = session;
  for (final item in PlayShowcase.itemsOf(session)) {
    kit.answers.put(item);
    AnswerValue value(bool me) => item.position == 2
        ? ScaleAnswer(me ? 4 : 5)
        : TextAnswer(me ? 'Ellerimi bu kadar sallıyor muyum?' : 'Gülmekten.');
    for (final (answered, user, me) in [
      (mine, TestSessions.me, true),
      (partner, TestSessions.partnerId, false),
    ]) {
      if (answered.contains(item.position)) {
        kit.answers.answers.add(
          AnswerRecord(itemId: item.id, userId: user, value: value(me)),
        );
      }
    }
  }
  return kit;
}

/// The journey behind a router: Birlikte and Bugün say who they are, and
/// [from] is pushed under the journey when given.
Future<GoRouter> _open(WidgetTester tester, PlayKit kit, {String? from}) async {
  final router = GoRouter(
    initialLocation: from ?? _session,
    routes: [
      GoRoute(
        path: Routes.togetherPlaces,
        builder: (context, _) => TextButton(
          onPressed: () => context.push(_session),
          child: const Text('Birlikte sayfası'),
        ),
      ),
      GoRoute(path: Routes.today, builder: (_, _) => const Text('Bugün')),
      GoRoute(
        path: '/guides/session/:id',
        builder: (_, state) =>
            GuideSessionScreen(activityId: state.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  await pumpPlay(
    tester,
    kit,
    Router.withConfig(config: router),
    device: AtchaDevice.standard.withHeight(1200),
  );
  if (from != null) {
    await tester.tap(find.text('Birlikte sayfası'));
    await _settle(tester);
  }
  return router;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await _settle(tester);
}

Finder _rich(String text) => find.textContaining(text, findRichText: true);

void main() {
  testWidgets('setup, the talk with its turns, two reflections, a warm wait', (
    tester,
  ) async {
    await _open(tester, _kit());
    expect(find.text('Hangi hâli oynayacaksınız?'), findsOneWidget);
    await _tap(tester, 'Hazırız');

    // The talk: the other one opens, one tap hands the turn over.
    expect(find.text('Sesli canlandırın'), findsOneWidget);
    expect(find.text("Sıra Hilal'de"), findsOneWidget);
    await _tap(tester, "Sıra Selman'a geçsin");
    expect(find.text("Sıra Selman'da"), findsOneWidget);
    expect(find.text("Sıra Hilal'e geçsin"), findsOneWidget);
    await _tap(tester, 'Konuştuk');

    // Hearts are given with the hearts, words on paper.
    expect(find.byType(HeartsComposer), findsOneWidget);
    await _tap(tester, 'Gönder');
    expect(find.byType(HeartsComposer), findsOneWidget, reason: 'nothing yet');
    await tester.tap(find.byKey(const ValueKey('heart-4')));
    await tester.pump();
    await _tap(tester, 'Gönder');
    expect(
      find.text('Onun taklidinde kendinle ilgili ne fark ettin?'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Çok kaş kaldırıyormuşum.');
    await tester.pump();
    await _tap(tester, 'Gönder');

    expect(_rich('Seninki'), findsOneWidget);
    expect(
      find.text('Hilal de yazınca cevaplarınızı birlikte okuyacaksınız.'),
      findsOneWidget,
    );
    expect(find.textContaining('bekleniyor'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('both answered: the two side by side, with names', (
    tester,
  ) async {
    await _open(tester, _kit(mine: {2, 3}, partner: {2, 3}));
    expect(_rich('gözünden'), findsOneWidget);
    expect(find.text("Selman'a göre"), findsNWidgets(2));
    expect(find.text("Hilal'e göre"), findsNWidgets(2));
    expect(find.byType(HeartsAnswer), findsNWidgets(2));
    expect(find.text('Gülmekten.'), findsOneWidget);
    // A close, never a walk back through the steps.
    expect(find.bySemanticsLabel('Kapat'), findsWidgets);
    expect(find.bySemanticsLabel('Geri'), findsNothing);
  });

  testWidgets('back between steps, the close always in its place', (
    tester,
  ) async {
    await _open(tester, _kit());
    expect(find.bySemanticsLabel('Geri'), findsNothing);
    expect(find.bySemanticsLabel('Kapat'), findsOneWidget);
    await _tap(tester, 'Hazırız');
    await tester.tap(find.bySemanticsLabel('Geri'));
    await _settle(tester);
    expect(find.text('Hangi hâli oynayacaksınız?'), findsOneWidget);
  });

  testWidgets('an answer you gave is behind you: back skips it', (
    tester,
  ) async {
    await _open(tester, _kit(mine: {2}));
    expect(
      find.text('Onun taklidinde kendinle ilgili ne fark ettin?'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('Geri'));
    await _settle(tester);
    expect(find.text('Sesli canlandırın'), findsOneWidget);
  });

  testWidgets('opened from Birlikte, closing goes back there', (tester) async {
    final router = await _open(tester, _kit(), from: Routes.togetherPlaces);
    expect(router.state.uri.path, _session);
    await tester.tap(find.bySemanticsLabel('Kapat'));
    await _settle(tester);
    expect(router.state.uri.path, Routes.togetherPlaces);
  });

  testWidgets('opened from a link, closing the answers lands on Birlikte', (
    tester,
  ) async {
    final router = await _open(tester, _kit(mine: {2, 3}, partner: {2, 3}));
    await tester.tap(find.widgetWithText(AtButton, 'Kapat'));
    await _settle(tester);
    expect(router.state.uri.path, Routes.togetherPlaces);
  });

  testWidgets('the day\'s journey from a link goes back to Bugün', (
    tester,
  ) async {
    final router = await _open(
      tester,
      _kit(mine: {2, 3}, dailySlot: 'journey'),
    );
    await _tap(tester, 'Tamam');
    expect(router.state.uri.path, Routes.today);
  });

  testWidgets('a journey that is gone offers the way back', (tester) async {
    final kit = _kit()..guides!.sessions.clear();
    final router = await _open(tester, kit);
    await _tap(tester, 'Geri dön');
    expect(router.state.uri.path, Routes.togetherPlaces);
  });
}
