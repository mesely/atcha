import 'package:atcha/features/play/presentation/hub/play_visuals.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

void main() {
  for (final width in [166.5, 169.0]) {
    testWidgets('metadata fits a $width px idea tile at 2x text', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: const MetaRow(
                items: [
                  (Icons.public, 'Uzak mesafe'),
                  (Icons.schedule, '30 dk'),
                ],
              ),
            ),
          ),
        ),
        textScale: 2,
        device: AtchaDevice.small,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Uzak mesafe'), findsOneWidget);
      expect(find.text('30 dk'), findsOneWidget);
      final text = tester.renderObject<RenderParagraph>(
        find.text('Uzak mesafe'),
      );
      // The full label wraps without reducing the requested text scale.
      expect(text.size.height, greaterThan(36));
      final bounds = tester.getRect(find.byType(MetaRow));
      for (final label in ['Uzak mesafe', '30 dk']) {
        final rect = tester.getRect(find.text(label));
        expect(rect.left, greaterThanOrEqualTo(bounds.left));
        expect(rect.right, lessThanOrEqualTo(bounds.right));
      }
    });
  }
}
