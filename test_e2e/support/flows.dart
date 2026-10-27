// Multi-step journeys shared by the scenarios.
import 'dart:async';

import 'package:flutter/material.dart';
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
  await d.untilText('Mühürle ve gönder');
  final format = item['format'];
  String shown;
  switch (format) {
    case 'text':
      await d.type(text);
      shown = text;
    case 'choice' || 'binary':
      final option = (item['options']! as List).first as Map;
      shown = (option['label']! as Map)['tr']! as String;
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
  if (submit) await d.tapText('Mühürle ve gönder');
  return shown;
}

/// Signs up through the email-code screens, reading the code from the mail
/// catcher. Ends on the first onboarding step. [entry] is the welcome
/// button ("Başlayalım").
Future<void> signInWithEmailUi(
  Driver d,
  String email, {
  String? shotPrefix,
  String entry = 'Başlayalım',
}) async {
  await d.untilText(
    'Her gün küçük bir soru. Cevaplarınız ikiniz de bitirince açılır.',
  );
  await d.settle(rounds: 30);
  if (shotPrefix != null) await d.screenshot('${shotPrefix}01_welcome');
  await d.tapText(entry);

  await d.untilText('E-posta ile başlayalım');
  await d.type(email);
  await d.settle(rounds: 2);
  if (shotPrefix != null) await d.screenshot('${shotPrefix}02_email');
  await d.tapText('Kodu gönder');

  await d.untilText('Kodunuz yolda');
  String? code;
  await d.until(
    () => (code = latestMailCode(d.env, email)) != null,
    reason: 'sign-in code for $email in the mail catcher',
  );
  expect(code, matches(RegExp(r'^\d{6}$')));
  // The code screen settles (send finished, field ready) before typing.
  await d.settle(rounds: 10);
  if (shotPrefix != null) await d.screenshot('${shotPrefix}03_code');
  await d.type(code!);
  await d.untilText('Size nasıl seslenelim?');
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

/// The invite code in the link on screen (`atcha.app/i/K7QM2XAB`).
String? inviteCodeOnScreen(Driver d) {
  final pattern = RegExp(r'^atcha\.app/i/([A-Z0-9]{8})$');
  for (final t in d.visibleTexts()) {
    final match = pattern.firstMatch(t);
    if (match != null) return match.group(1);
  }
  return null;
}

/// Pull-to-refresh on the first scrollable.
Future<void> pullToRefresh(Driver d) async {
  // The screen's own RefreshIndicator, run exactly as a completed pull runs
  // it (its onRefresh, with the indicator showing). The drag gesture itself
  // is the framework's; under the driver's alternating fake/real clock a
  // fling is not reliably delivered while a route settles.
  final indicator = find.byWidgetPredicate((w) => w is RefreshIndicator);
  await d.untilFound(indicator);
  unawaited(d.tester.state<RefreshIndicatorState>(indicator.last).show());
  await d.settle(rounds: 10);
}

/// The app's user (already signed up on [Driver.client]) invites a new
/// partner, who accepts through the API. Returns the partner.
Future<Partner> linkPartnerApi(Driver d, String partnerName) {
  return d.api(() async {
    // Today first, as the app would: it creates the couple's daily item.
    await d.client.rpc<Object?>(
      'get_today',
      params: {'p_timezone': 'Europe/Istanbul'},
    );
    final code =
        (((await d.client.rpc<Object?>('create_invite'))! as List).first
                as Map)['code']!
            as String;
    final partner = await Partner.create(d.env, partnerName);
    await partner.acceptInvite(code);
    return partner;
  });
}

/// Rows in `analytics_events` named [name] for [userId] (service role).
Future<int> analyticsCount(Driver d, Admin admin, String userId, String name) =>
    d.api(() async {
      final rows = await admin.client
          .from('analytics_events')
          .select('id')
          .eq('user_id', userId)
          .eq('name', name);
      return rows.length;
    });

/// How many `submit_answer` requests left the device while online.
int submitsSent(Driver d) =>
    d.network.sent.where((p) => p.endsWith('/rpc/submit_answer')).length;

/// Waits for Today after a launch. A couple linked in the last 48 hours
/// sees "Bağlandınız" once first; that moment is acknowledged here.
Future<void> landOnToday(Driver d) async {
  await d.until(
    () => d.location() == '/today' || d.location() == '/connected',
    reason: 'Today (or the one-time connected moment)',
  );
  if (d.location() == '/connected') {
    await d.untilText('Bağlandınız.');
    await d.tapText('Devam et');
  }
  await d.untilLocation('/today');
}
