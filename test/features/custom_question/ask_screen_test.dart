import 'package:atcha/app/router.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/custom_question/data/custom_question_repository.dart';
import 'package:atcha/features/custom_question/domain/custom_question.dart';
import 'package:atcha/features/custom_question/presentation/ask_screen.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/pump.dart';

Future<FakeCustomQuestionRepository> pumpAsk(
  WidgetTester tester, {
  SessionSnapshot? session,
  bool premium = true,
  List<AskedQuestion> asked = const [],
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
}) async {
  final view = tester.view;
  view.physicalSize = device.size * device.pixelRatio;
  view.devicePixelRatio = device.pixelRatio;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(view.reset);

  final repo = FakeCustomQuestionRepository(
    premium: premium,
    asked: [...asked],
  );
  Widget stub(String name) => Scaffold(body: Center(child: Text(name)));
  final router = GoRouter(
    initialLocation: Routes.ask,
    routes: [
      GoRoute(path: Routes.ask, builder: (_, _) => const AskScreen()),
      GoRoute(
        path: '/answer/:itemId',
        builder: (_, state) => stub('answer ${state.pathParameters['itemId']}'),
      ),
      GoRoute(path: Routes.connect, builder: (_, _) => stub('connect')),
      GoRoute(path: '/premium', builder: (_, _) => stub('premium')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sessionProvider.overrideWith(
          () => FixedSession(session ?? TestSessions.connected()),
        ),
        entitlementProvider.overrideWith(
          (ref) async => premium
              ? const Entitlement(isPremium: true, purchasedByMe: true)
              : Entitlement.free,
        ),
        customQuestionRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildAtchaTheme(),
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return repo;
}

void main() {
  testWidgets('premium: write, pick a format, send, land on the answer', (
    tester,
  ) async {
    final repo = await pumpAsk(tester);
    final send = find.widgetWithText(AtButton, 'Soruyu gönder');
    expect(tester.widget<AtButton>(send).onPressed, isNull);

    await tester.enterText(
      find.byType(EditableText).first,
      'Bu hafta seni en çok ne mutlu etti?',
    );
    await tester.pump();
    expect(find.textContaining('için'), findsOneWidget, reason: 'for partner');

    // Two options: the binary format shows exactly two fields.
    await tester.tap(find.text('İkisinden biri'));
    await tester.pump();
    expect(find.byType(EditableText), findsNWidgets(3));
    await tester.enterText(find.byType(EditableText).at(1), 'Deniz');
    await tester.enterText(find.byType(EditableText).at(2), 'Dağ');
    await tester.pump();

    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(repo.drafts.single.format, AskFormat.binary);
    expect(repo.drafts.single.options, ['Deniz', 'Dağ']);
    expect(find.text('answer ask-item-1'), findsOneWidget);
  });

  testWidgets('choice: options on the sheet, up to four, the last one '
      'removable', (tester) async {
    final repo = await pumpAsk(tester);
    await tester.enterText(
      find.byType(EditableText).first,
      'Bir hafta sonu kaçsak nereye gideriz?',
    );
    await tester.tap(find.text('Seçenekler'));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNWidgets(3));
    expect(find.bySemanticsLabel('Son seçeneği kaldır'), findsNothing);

    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.bySemanticsLabel('Seçenek ekle'));
      await tester.tap(find.bySemanticsLabel('Seçenek ekle'));
      await tester.pumpAndSettle();
    }
    expect(find.byType(EditableText), findsNWidgets(5));
    expect(
      find.bySemanticsLabel('Seçenek ekle'),
      findsNothing,
      reason: 'max 4',
    );

    await tester.ensureVisible(find.bySemanticsLabel('Son seçeneği kaldır'));
    await tester.tap(find.bySemanticsLabel('Son seçeneği kaldır'));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNWidgets(4));

    for (final (i, text) in ['Kaş', 'Kapadokya', 'Ayvalık'].indexed) {
      await tester.enterText(find.byType(EditableText).at(i + 1), text);
    }
    await tester.pump();
    await tester.tap(find.widgetWithText(AtButton, 'Soruyu gönder'));
    await tester.pumpAndSettle();
    expect(repo.drafts.single.format, AskFormat.choice);
    expect(repo.drafts.single.options, ['Kaş', 'Kapadokya', 'Ayvalık']);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('choice sheet on 360px at $scale text: all four options send', (
      tester,
    ) async {
      final repo = await pumpAsk(
        tester,
        device: AtchaDevice.small,
        textScale: scale,
      );
      await tester.enterText(
        find.byType(EditableText).first,
        'Birlikte nereye gidelim?',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Seçenekler').hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seçenekler'));
      await tester.pump();
      for (var i = 0; i < 2; i++) {
        // At 2× text the sheet is far above the format picker.
        await tester.scrollUntilVisible(
          find.text('Seçenek ekle').hitTestable(),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Seçenek ekle'));
        await tester.pump();
      }
      expect(find.byType(EditableText), findsNWidgets(5));
      final send = find.widgetWithText(AtButton, 'Soruyu gönder');
      for (var i = 1; i <= 4; i++) {
        final field = find.byType(EditableText).at(i);
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        await tester.enterText(field, 'Yer $i');
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(repo.drafts.single.options, ['Yer 1', 'Yer 2', 'Yer 3', 'Yer 4']);
      expect(find.text('answer ask-item-1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the three kinds are three columns; the three answers are '
      'never two and a half', (tester) async {
    await pumpAsk(tester, device: AtchaDevice.small);
    Rect of(String key) => tester.getRect(find.byKey(ValueKey(key)));
    // Kinds: three across, one row, equal.
    final q = of('ask-kind-text');
    final h = of('ask-kind-hearts');
    final r = of('ask-kind-rank');
    expect(q.top, h.top);
    expect(h.top, r.top);
    expect(q.width, closeTo(h.width, 0.01));
    // Answers (shown for a question of your own): 2 + 1 on a compact phone,
    // the last spanning the row.
    final text = of('ask-format-text');
    final choice = of('ask-format-choice');
    final binary = of('ask-format-binary');
    expect(text.top, choice.top);
    expect(binary.top, greaterThan(text.top));
    expect(binary.width, closeTo(text.width + choice.width + 8, 0.5));
  });

  testWidgets('on a phone with room the three answers share one row', (
    tester,
  ) async {
    await pumpAsk(tester, device: AtchaDevice.large);
    Rect of(String key) => tester.getRect(find.byKey(ValueKey(key)));
    expect(of('ask-format-text').top, of('ask-format-choice').top);
    expect(of('ask-format-choice').top, of('ask-format-binary').top);
  });

  testWidgets('not premium: a sample sheet and the way to Atcha+', (
    tester,
  ) async {
    await pumpAsk(tester, premium: false);
    expect(find.byType(EditableText), findsNothing);
    expect(
      find.text("Kendi sorularınızı sormak Atcha+'a dahil."),
      findsOneWidget,
    );
    await tester.tap(find.text("Atcha+'a bakın"));
    await tester.pumpAndSettle();
    expect(find.text('premium'), findsOneWidget);
  });

  testWidgets('no partner: the invite, nothing to write yet', (tester) async {
    await pumpAsk(tester, session: TestSessions.solo());
    expect(find.byType(EditableText), findsNothing);
    expect(
      find.text('Bu soruyu paylaşmak için önce partnerinle bağlan.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Partnerini davet et'));
    await tester.pumpAndSettle();
    expect(find.text('connect'), findsOneWidget);
  });

  testWidgets('the questions between you say who asked and where they stand', (
    tester,
  ) async {
    AskedQuestion q(String id, {required bool byMe, bool revealed = false}) =>
        AskedQuestion.fromJson({
          'id': 'act-$id',
          'created_by_me': byMe,
          'created_at': '2026-10-01T10:00:00Z',
          'item': {
            'id': 'item-$id',
            'prompt': {'tr': 'Soru $id', 'en': 'Q $id'},
            'format': 'text',
            'my_answered': revealed,
            'partner_answered': true,
            'revealed': revealed,
          },
        });
    await pumpAsk(
      tester,
      asked: [q('1', byMe: false), q('2', byMe: true, revealed: true)],
    );
    // The page builds its parts as they come into view.
    await tester.scrollUntilVisible(
      find.text('Soru 2'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Sıra sende'), findsOneWidget);
    expect(find.text('Birlikte açıldı'), findsOneWidget);
    expect(find.text('Sen sordun'), findsOneWidget);
    expect(find.textContaining('sordu'), findsNWidgets(2));
  });
}
