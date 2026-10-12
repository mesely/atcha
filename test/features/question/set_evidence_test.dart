import 'package:atcha/design/design.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';
import 'package:atcha/features/question/presentation/widgets/strengthen_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_v103_repositories.dart';
import '../../helpers/pump.dart';

SetEvidence evidence() => SetEvidence.fromJson({
  'set_type': 'guide',
  'set_id': 'g_v103_once_anla',
  'applies': const {
    'tr': 'Partnerinin deneyimini anlamak için sırayla dinleyin.',
  },
  'source': {
    'citation': 'Reis & Shaver (1988)',
    'summary': {'tr': 'Dinlenildiğini hissetmek yakınlıkla ilişkilidir. ' * 20},
    'limits': const {
      'tr': 'Bu bir ilişki puanı veya terapi değildir. Her çiftin deneyimi farklıdır.',
    },
    'url': 'https://doi.org/10.1002/9780470998557.ch20',
  },
});
void main() {
  test('source, limitations and language fallback retain the mapped set', () {
    final e = evidence();
    expect(e.setId, 'g_v103_once_anla');
    expect(e.citation, 'Reis & Shaver (1988)');
    expect(e.pick(e.limits, 'en'), contains('terapi değildir'));
    expect(Uri.parse(e.url!).scheme, 'https');
  });
  for (final theme in AtchaThemeVariant.values) {
    testWidgets('${theme.name}: one closed box; sheet scrolls at 360px/2x', (
      tester,
    ) async {
      final repo = FakeSetEvidenceRepository()..rows['item'] = evidence();
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [setEvidenceRepositoryProvider.overrideWithValue(repo)],
          child: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(24),
              child: StrengthenLink(itemId: 'item'),
            ),
          ),
        ),
        variant: theme,
        device: AtchaDevice.small,
        textScale: 2,
      );
      await tester.pumpAndSettle();
      final link = find.byKey(const ValueKey('strengthen-item'));
      expect(link, findsOneWidget);
      expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
      // Closed by default: only the question, no research text or source.
      expect(find.text('Reis & Shaver (1988)'), findsNothing);
      final launches = <MethodCall>[];
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        launches.add(call);
        return true;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.tap(
        find.text('Bu etkinlik ilişkinizi güçlendirmeye nasıl yardım ediyor?'),
      );
      await tester.pumpAndSettle();
      // 1.0.5 (23): no section headers; the italic citation is the link.
      expect(find.text('KISACA'), findsNothing);
      expect(find.text('Anladım'), findsOneWidget);
      final citation = find.byKey(const ValueKey('strengthen-citation'));
      await tester.ensureVisible(citation);
      await tester.pumpAndSettle();
      await tester.tap(citation);
      await tester.pumpAndSettle();
      expect(launches.single.method, 'launch');
      final arguments = (launches.single.arguments as Map)
          .cast<String, Object?>();
      expect(arguments['url'], evidence().url);
      expect(arguments['useWebView'], isFalse);
      expect(arguments['useSafariVC'], isFalse);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('an unmapped custom question has no evidence link', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          setEvidenceRepositoryProvider.overrideWithValue(
            FakeSetEvidenceRepository(),
          ),
        ],
        child: const StrengthenLink(itemId: 'custom'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AtchaPressable), findsNothing);
  });
}
