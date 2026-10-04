import 'package:atcha/design/design.dart';
import 'package:atcha/features/couple/domain/invite.dart';
import 'package:atcha/features/couple/presentation/widgets/invite_views.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/presentation/widgets/memory_mosaic.dart';
import 'package:atcha/features/play/presentation/hub/hub_cards.dart';
import 'package:atcha/features/question/presentation/widgets/answer_composer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

/// The three 2× text layouts that used to overflow on a 360 pt phone: the
/// guide shelf (a fixed height), the invite ticket's expiry row and the
/// memories month divider. Each must lay out with no overflow at 1× and 2×.
void main() {
  for (final scale in [1.0, 2.0]) {
    group('${scale}x text, 360 pt', () {
      testWidgets('guide shelf sizes to its tallest card', (tester) async {
        final guides = [
          for (final (i, title) in [
            'Üç güzel şey',
            'Gün sonu sohbeti ve küçük bir teşekkür',
          ].indexed)
            GuideSummary.fromJson({
              'id': 'g-$i',
              'category': 'appreciation',
              'title': {'tr': title},
              'subtitle': const {
                'tr':
                    'Bu haftadan birbirinize üç küçük şey anlatın, '
                    'acele etmeden.',
              },
              'intro': const {'tr': ''},
              'minutes': 10,
              'tone': 'light',
              'art': '',
              'step_count': 4,
              'active_session': i == 1 ? 's-1' : null,
            }),
        ];
        await pumpScreen(
          tester,
          ProviderScope(
            child: Scaffold(
              body: SingleChildScrollView(
                child: AtchaShelf.children(
                  itemWidth: 300,
                  height: null,
                  children: [
                    for (final g in guides)
                      GuideCard(guide: g, expand: true, onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
          device: AtchaDevice.small,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        final heights = tester
            .widgetList<GuideCard>(find.byType(GuideCard))
            .map((w) => tester.getSize(find.byWidget(w)).height)
            .toSet();
        // Stretched to the tallest: every card has the same height.
        expect(heights, hasLength(1));
      });

      testWidgets('invite ticket keeps expiry and copy readable', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: InviteCodeCard(
                invite: InviteCode(
                  code: 'K7QM2XAB',
                  expiresAt: DateTime(2026, 10, 8),
                ),
                onCopy: () {},
              ),
            ),
          ),
          device: AtchaDevice.small,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        final copy = find.text('Kodu kopyala');
        expect(copy, findsOneWidget);
        final expiry = find.textContaining('geçerli');
        if (scale > 1.5) {
          // Stacked: the action sits below the expiry line.
          expect(
            tester.getTopLeft(copy).dy,
            greaterThan(tester.getBottomLeft(expiry).dy),
          );
        }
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
