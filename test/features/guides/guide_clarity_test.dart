import 'package:atcha/core/realtime/couple_pulse.dart';
import 'package:atcha/features/guides/data/guides_repository.dart';
import 'package:atcha/features/guides/presentation/guide_screen.dart';
import 'package:atcha/features/guides/presentation/guide_session_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_guides_repository.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeGuidesRepository guides,
  Widget child,
) async {
  final overrides = await PlayKit().overrides();
  await pumpScreen(
    tester,
    ProviderScope(
      overrides: [
        ...overrides,
        guidesRepositoryProvider.overrideWithValue(guides),
      ],
      child: child,
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

FakeGuidesRepository _guides() => FakeGuidesRepository(
  catalog: GuideFixtures.catalog(),
  guides: {for (final g in GuideFixtures.guides()) g.id: g},
  sessions: {'guide-act-1': GuideFixtures.session()},
);

void main() {
  testWidgets('the intro shows the steps, not a lecture about them', (
    tester,
  ) async {
    await _pump(
      tester,
      _guides(),
      const GuideScreen(guideId: 'g_uc_guzel_sey'),
    );
    await tester.scrollUntilVisible(find.text('Adımlar'), 300);
    expect(find.text('Nasıl yapılıyor?'), findsNothing);
    expect(find.textContaining('Toplam'), findsNothing);
    expect(find.textContaining(' adım'), findsNothing);
    expect(find.textContaining(' dk'), findsNothing);
    expect(find.textContaining('İlk soru'), findsNothing);
    expect(find.textContaining('Atcha+'), findsNothing);
    expect(find.text('Cevaplar ikiniz de yazınca açılır.'), findsNothing);
  });

  testWidgets('your partner\'s answer is news, live through the pulse; '
      'where they are otherwise is not narrated', (tester) async {
    final guides = _guides();
    await _pump(
      tester,
      guides,
      const GuideSessionScreen(activityId: 'guide-act-1'),
    );
    // To the question step (the setup, the part said out loud, the answer).
    for (final button in ['Hazırız', 'Konuştuk']) {
      await tester.tap(find.text(button));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.textContaining('henüz başlamadı'), findsNothing);
    expect(find.text('Hilal cevapladı, sıra sende'), findsNothing);

    guides.sessions['guide-act-1'] = GuideFixtures.session(
      partnerAnswered: true,
    );
    ProviderScope.containerOf(tester.element(find.byType(GuideSessionScreen)))
        .read(pulseVersionsProvider.notifier)
        .bump(PulseTopic.sessions);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Hilal cevapladı, sıra sende'), findsOneWidget);
    expect(find.textContaining('cevaplarını bitirdi'), findsNothing);
  });
}
