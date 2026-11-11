import 'package:atcha/app/theme_choice.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => loveFigures = true);

  testWidgets('a scene without figures is drawn with two paper objects', (
    tester,
  ) async {
    loveFigures = false;
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: LoveFigure(AtchaLove.cheers, height: 160)),
      ),
    );
    expect(find.byType(AtObject), findsNWidgets(2));
    expect(find.byType(Image), findsNWidgets(2));
    loveFigures = true;
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: LoveFigure(AtchaLove.cheers, height: 160)),
      ),
    );
    expect(find.byType(AtObject), findsNothing);
  });

  test('the choice is kept on the device, figures by default', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    expect(c.read(sceneFiguresProvider), isTrue);
    c.read(sceneFiguresProvider.notifier).set(false);
    expect(c.read(sceneFiguresProvider), isFalse);
    expect(prefs.getBool(sceneFiguresKey), isFalse);
  });
}
