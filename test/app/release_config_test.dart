import 'package:atcha/app/env.dart';
import 'package:atcha/app/legal_links.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

void main() {
  group('Firebase options from defines', () {
    test('all four present: explicit options', () {
      final o = firebaseOptionsFrom(
        apiKey: 'key',
        appId: '1:123:android:abc',
        senderId: '123',
        projectId: 'atcha-prod',
      );
      expect(o, isNotNull);
      expect(o!.projectId, 'atcha-prod');
      expect(o.messagingSenderId, '123');
    });

    test('any missing: null, so Firebase reads the platform files', () {
      expect(
        firebaseOptionsFrom(
          apiKey: 'key',
          appId: '',
          senderId: '123',
          projectId: 'atcha-prod',
        ),
        isNull,
      );
    });

    test('this build has no Firebase defines and push stays off', () {
      expect(Env.pushEnabled, isFalse);
      expect(
        firebaseOptionsFrom(
          apiKey: Env.firebaseApiKey,
          appId: Env.firebaseAppId,
          senderId: Env.firebaseSenderId,
          projectId: Env.firebaseProjectId,
        ),
        isNull,
      );
    });
  });

  group('legal pages', () {
    test('both are https pages', () {
      for (final page in LegalPage.values) {
        expect(page.uri.scheme, 'https', reason: '$page');
        expect(page.uri.host, isNotEmpty, reason: '$page');
      }
      expect(LegalPage.privacy.uri, isNot(LegalPage.terms.uri));
    });

    testWidgets('links are two labelled tap targets', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, const Center(child: LegalLinks()));
      expect(find.bySemanticsLabel('Gizlilik Politikası'), findsOneWidget);
      expect(find.bySemanticsLabel('Kullanım Koşulları'), findsOneWidget);
      for (final label in ['Gizlilik Politikası', 'Kullanım Koşulları']) {
        final size = tester.getSize(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(AtchaPressable),
          ),
        );
        expect(size.height, greaterThanOrEqualTo(AtchaSpace.minTarget));
      }
      handle.dispose();
    });
  });
}
