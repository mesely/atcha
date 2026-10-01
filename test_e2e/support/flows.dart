// Multi-step journeys shared by the scenarios.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver.dart';
import 'stack.dart';

/// Today's item as the server sees it for the app's user.
Future<Map<String, Object?>> todayItem(Driver d) async {
  final today = await d.api(
    () => d.client.rpc<Object?>(
      'get_today',
      params: {'p_timezone': 'Europe/Istanbul'},
    ),
  );
  final item = (today! as Map)['item'];
  if (item is! Map) fail('get_today returned no item: $today');
  return item.cast<String, Object?>();
}

String promptOf(Map<String, Object?> item) =>
    ((item['prompt']! as Map)['tr'] ?? (item['prompt']! as Map)['en'])!
        as String;

/// Fills the composer the way a person would for the item's format, then
/// taps "Gönder". Returns what a quote of the answer contains.
Future<String> answerInUi(
  Driver d,
  Map<String, Object?> item,
  String text, {
  bool submit = true,
}) async {
  await d.untilText('Gönder');
  final format = item['format'];
  String shown;
  switch (format) {
    case 'text':
      await d.type(text);
      shown = text;
    case 'choice' || 'binary':
      final option = (item['options']! as List).first as Map;
      shown = ((option['label']! as Map)['tr'])! as String;
      await d.tapText(shown);
    case 'who':
      await d.tapText('Ben');
      shown = 'Ben';
    case 'scale':
      await d.tap(find.bySemanticsLabel(RegExp('^4')));
      shown = '4';
    default:
      fail('Unknown format $format');
  }
  if (submit) await d.tapText('Gönder');
  return shown;
}

/// Signs up through the email-code screens, reading the code from the mail
/// catcher. Ends on the first onboarding step.
Future<void> signInWithEmailUi(
  Driver d,
  String email, {
  String? shotPrefix,
}) async {
  await d.untilText('Her gün biraz daha yakın.');
  await d.settle(rounds: 30);
  if (shotPrefix != null) await d.screenshot('${shotPrefix}01_welcome');
  await d.tapText('Başla');

  await d.untilText('E-postanla başlayalım.');
  await d.type(email);
  await d.settle(rounds: 2);
  if (shotPrefix != null) await d.screenshot('${shotPrefix}02_email');
  await d.tapText('Kodu gönder');

  await d.untilText('E-postanı kontrol et.');
  String? code;
  await d.until(
    () => (code = latestMailCode(d.env, email)) != null,
    reason: 'sign-in code for $email in the mail catcher',
  );
  expect(code, matches(RegExp(r'^\d{6}$')));
  if (shotPrefix != null) await d.screenshot('${shotPrefix}03_code');
  await d.type(code!);
  await d.untilText('Sana nasıl seslenelim?');
}

/// A fast path for scenarios that are not about sign-up: a password user
/// created on the app's own client (so the app starts signed in) and
/// onboarded through the RPC. The app then opens straight on Today.
Future<String> signUpAndOnboardApi(Driver d, String name) async {
  final email = uniqueEmail(name);
  final userId = await d.api(() async {
    final res = await d.client.auth.signUp(
      email: email,
      password: 'Pw-$runId-x9!',
    );
    await d.client.rpc<Object?>(
      'complete_onboarding',
      params: {
        'p_display_name': name,
        'p_relationship_start': null,
        'p_long_distance': false,
        'p_timezone': 'Europe/Istanbul',
      },
    );
    return res.user!.id;
  });
  return userId;
}

/// The invite code on screen (`K7QM 2XAB`), without the space.
String? inviteCodeOnScreen(Driver d) {
  final pattern = RegExp(r'^[A-Z0-9]{4} [A-Z0-9]{4}$');
  for (final t in d.visibleTexts()) {
    if (pattern.hasMatch(t)) return t.replaceAll(' ', '');
  }
  return null;
}

/// Pull-to-refresh on the first scrollable.
Future<void> pullToRefresh(Driver d) async {
  await d.tester.fling(
    find.byType(Scrollable).first,
    const Offset(0, 400),
    1200,
  );
  await d.settle(rounds: 10);
}
