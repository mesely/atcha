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
  testWidgets('the intro says who does what, how long and what completes it', (
    tester,
  ) async {
    await _pump(
      tester,
      _guides(),
      const GuideScreen(guideId: 'g_uc_guzel_sey'),
    );
    await tester.scrollUntilVisible(find.text('Nasıl yapılıyor?'), 300);
    expect(
      find.textContaining('Bir soruyu ikiniz de ayrı ayrı cevaplıyorsunuz.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Bir adımı birlikte yapıyorsunuz'),
      findsOneWidget,
    );
    expect(find.textContaining('Toplam 5 dakika kadar.'), findsOneWidget);
    expect(
      find.text(
        "İkinizin de cevapları açılınca yolculuk tamamlanır ve Konuş'ta kalır.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('the partner\'s progress updates live through the pulse', (
    tester,
  ) async {
    final guides = _guides();
    await _pump(
      tester,
      guides,
      const GuideSessionScreen(activityId: 'guide-act-1'),
    );
    expect(find.text('Hilal henüz başlamadı'), findsOneWidget);

    guides.sessions['guide-act-1'] = GuideFixtures.session(
      partnerAnswered: true,
    );
    ProviderScope.containerOf(tester.element(find.byType(GuideSessionScreen)))
        .read(pulseVersionsProvider.notifier)
        .bump(PulseTopic.sessions);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Hilal cevaplarını bitirdi'), findsOneWidget);
  });
}
