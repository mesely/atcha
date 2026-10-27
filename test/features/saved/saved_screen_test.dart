import 'dart:async';

import 'package:atcha/app/router.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/saved/domain/saved_item.dart';
import 'package:atcha/features/saved/presentation/saved_providers.dart';
import 'package:atcha/features/saved/presentation/saved_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/biz_fixtures.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_us_repository.dart';
import '../us/us_test_harness.dart';

/// Controls network completion without replacing the production controller.
class _SavedRepository extends FakeSavedItemsRepository {
  _SavedRepository({required super.items});

  final pages = <(SavedCursor?, int)>[];
  Iterable<(SavedCursor?, int)> get shelfPages =>
      pages.where((page) => page.$2 == savedPageSize);
  Completer<void>? listGate;
  Completer<void>? writeGate;
  AppFailure? writeFailure;

  @override
  Future<List<SavedItem>> list({SavedCursor? cursor, int limit = 30}) async {
    pages.add((cursor, limit));
    await listGate?.future;
    return super.list(cursor: cursor, limit: limit);
  }

  @override
  Future<bool> setSaved(String itemId, {required bool saved}) async {
    await writeGate?.future;
    if (writeFailure case final failure?) throw failure;
    return super.setSaved(itemId, saved: saved);
  }
}

Future<void> _pumpSaved(
  WidgetTester tester,
  FakeSavedItemsRepository repository, {
  Widget child = const SavedScreen(),
}) async => pumpUs(
  tester,
  overrides: usOverrides(
    session: UsFixtures.richSession(),
    repository: FakeUsRepository(),
    prefs: await testPrefs(),
    saved: repository,
  ),
  child: child,
);

Finder get _firstCard => find.byKey(const ValueKey('s1'));
Finder get _removeFirst => find.descendant(
  of: _firstCard,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is AtchaIconButton &&
        widget.semanticLabel == 'Kaydedilenlerden çıkar',
  ),
);

void main() {
  testWidgets(
    'direct-open bootstrap stays loading until the saved list resolves',
    (tester) async {
      final gate = Completer<void>();
      final repo = _SavedRepository(items: [])..listGate = gate;
      await _pumpSaved(tester, repo);
      expect(find.byType(Skeleton), findsNWidgets(2));
      expect(find.text('Burada yerini bulacak.'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('Burada yerini bulacak.'), findsOneWidget);
      expect(find.text('Cevapları aç'), findsNothing);
    },
  );

  testWidgets(
    'direct-open load failure retries and recovers both saved answers',
    (tester) async {
      final repo = _SavedRepository(items: BizFixtures.savedItems())
        ..listFailure = const OfflineFailure();
      await _pumpSaved(tester, repo);
      expect(find.text('Tekrar dene'), findsOneWidget);
      expect(_firstCard, findsNothing);

      repo.listFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Tekrar dene'), findsNothing);
      expect(_firstCard, findsOneWidget);
      expect(repo.shelfPages, hasLength(2));
      expect(
        find.text(
          'Gülüşü çok tanıdık geldi. Sanki yıllardır biliyormuşum gibi.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('opening a saved card navigates with its item id', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: Routes.saved,
      routes: [
        GoRoute(path: Routes.saved, builder: (_, _) => const SavedScreen()),
        GoRoute(
          path: '/answer/:id',
          builder: (_, state) => Text('Answer ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await _pumpSaved(
      tester,
      FakeSavedItemsRepository(items: BizFixtures.savedItems()),
      child: Router.withConfig(config: router),
    );
    final open = find.descendant(
      of: _firstCard,
      matching: find.text('Cevapları aç'),
    );
    await tester.ensureVisible(open);
    await tester.pump();
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/answer/q-kept-1');
    expect(find.text('Answer q-kept-1'), findsOneWidget);
  });

  testWidgets('remove and undo restore the card at its original position', (
    tester,
  ) async {
    final items = BizFixtures.savedItems();
    final repo = FakeSavedItemsRepository(
      items: [...items],
      savable: items.map((item) => item.itemId).toSet(),
    );
    await _pumpSaved(tester, repo);
    await tester.tap(_removeFirst);
    await tester.pumpAndSettle();
    expect(_firstCard, findsNothing);
    expect(find.byKey(const ValueKey('undo-s1')), findsOneWidget);
    expect(find.text('2 cevap'), findsOneWidget);
    expect(repo.calls, [('q-kept-1', false)]);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('undo-s1')), findsNothing);
    expect(_firstCard, findsOneWidget);
    expect(find.text('3 cevap'), findsOneWidget);
    expect(
      tester.getTopLeft(_firstCard).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('s2'))).dy),
    );
    expect(repo.calls, [('q-kept-1', false), ('q-kept-1', true)]);
    await tester.pump(savedUndoWindow + const Duration(seconds: 1));
    expect(_firstCard, findsOneWidget, reason: 'undo cancels the expiry timer');
  });

  testWidgets('the last removal becomes empty only after the undo window', (
    tester,
  ) async {
    final repo = FakeSavedItemsRepository(
      items: [BizFixtures.savedItems().first],
    );
    await _pumpSaved(tester, repo);
    await tester.tap(_removeFirst);
    await tester.pumpAndSettle();
    expect(find.text('Geri al'), findsOneWidget);
    expect(find.text('Burada yerini bulacak.'), findsNothing);
    await tester.pump(savedUndoWindow);
    await tester.pump();
    expect(find.text('Geri al'), findsNothing);
    expect(find.text('Burada yerini bulacak.'), findsOneWidget);
  });

  testWidgets('failed removal returns the optimistically removed card', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repo = _SavedRepository(items: BizFixtures.savedItems())
      ..writeGate = gate
      ..writeFailure = const OfflineFailure();
    await _pumpSaved(tester, repo);
    await tester.tap(_removeFirst);
    await tester.pump();
    expect(_firstCard, findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(_firstCard, findsOneWidget);
    expect(find.text('Geri al'), findsNothing);
    expect(repo.items, hasLength(3));
    expect(find.text('3 cevap'), findsOneWidget);
  });

  testWidgets('more loads older cards once and stops after the final page', (
    tester,
  ) async {
    final repo = _SavedRepository(
      items: [
        for (var i = 0; i <= savedPageSize; i++)
          Round4Fixtures.savedItem(
            id: 'saved-${i.toString().padLeft(2, '0')}',
            itemId: 'item-$i',
          ),
      ],
    );
    await _pumpSaved(tester, repo);
    expect(find.text('30 cevap'), findsOneWidget);
    final more = find.text('Daha fazlasını göster');
    final moreButton = find.ancestor(
      of: more,
      matching: find.byType(AtchaButton),
    );
    await tester.scrollUntilVisible(more, 500, maxScrolls: 100);
    await tester.pump();
    final gate = Completer<void>();
    repo.listGate = gate;
    await tester.tap(moreButton);
    await tester.pump();
    expect(repo.shelfPages, hasLength(2));
    expect(repo.shelfPages.last.$1!.beforeId, 'saved-29');
    expect(repo.shelfPages.last.$2, savedPageSize);
    await tester.tap(moreButton);
    await tester.pump();
    expect(
      repo.shelfPages,
      hasLength(2),
      reason: 'no duplicate in-flight page',
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-30')), findsOneWidget);
    expect(more, findsNothing);
    await tester.scrollUntilVisible(
      find.text('31 cevap'),
      -500,
      maxScrolls: 100,
    );
    expect(find.text('31 cevap'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
