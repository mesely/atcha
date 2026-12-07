import 'package:atcha/features/couple/domain/invite.dart';
import 'package:atcha/features/couple/presentation/widgets/invite_views.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/presentation/widgets/memory_mosaic.dart';
import 'package:atcha/features/onboarding/presentation/widgets/flow_layout.dart';
import 'package:atcha/features/question/presentation/widgets/answer_composer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

/// The three 2× text layouts that used to overflow on a 360 pt phone: the
/// guide shelf (a fixed height), the invite ticket's expiry row and the
/// memories month divider. Each must lay out with no overflow at 1× and 2×.
void main() {
  for (final scale in [1.0, 2.0]) {
    group('${scale}x text, 360 pt', () {

      testWidgets('invite paper keeps link, expiry and share readable', (
        tester,
      ) async {
        final invite = InviteCode(
          code: 'K7QM2XAB',
          expiresAt: DateTime(2026, 10, 8),
        );
        await pumpScreen(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
              child: FlowCard(
                eyebrow: 'Davet bağlantınız',
                eyebrowTrailing: InviteExpiry(expiresAt: invite.expiresAt),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InviteLinkField(invite: invite, onCopy: () {}),
                    const SizedBox(height: 18),
                    FlowButton(label: 'Bağlantıyı paylaş', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
          device: AtchaDevice.small,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('K7QM2XAB'), findsOneWidget);
        expect(find.textContaining('Son gün'), findsOneWidget);
        // The share label is never cut short with an ellipsis.
        final share = tester.renderObject<RenderParagraph>(
          find.text('Bağlantıyı paylaş'),
        );
        expect(share.didExceedMaxLines, isFalse);
      });

      testWidgets('memories month divider fits', (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: MemoryMosaic(
                  memories: [
                    for (var i = 0; i < 3; i++)
                      Memory(
                        id: 'm-$i',
                        title: 'Anı $i',
                        body: '',
                        happenedOn: DateTime(2026, 9, 10 + i),
                        category: MemoryCategory.date,
                        createdBy: 'u-1',
                        photos: const [],
                      ),
                  ],
                  people: const MemoryPeople(myId: 'u-1', myName: 'Selin'),
                  onOpen: (_) {},
                ),
              ),
            ),
          ),
          device: AtchaDevice.small,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('2026'), findsWidgets);
      });
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('would-you-rather halves at ${scale}x, 360 pt', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SplitComposer(
              labels: const [
                'Mum ışığında akşam yemeği',
                'Yıldızların altında piknik',
              ],
              selected: 0,
              onSelected: (_) {},
            ),
          ),
        ),
        device: AtchaDevice.small,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      final a = tester.getRect(find.text('Mum ışığında akşam yemeği'));
      final b = tester.getRect(find.text('Yıldızların altında piknik'));
      if (scale > 1.5) {
        // Stacked: each option has the full width, B under A.
        expect(b.top, greaterThan(a.bottom));
      } else {
        // Side by side, as designed.
        expect(b.left, greaterThan(a.right));
      }
    });
  }
}
