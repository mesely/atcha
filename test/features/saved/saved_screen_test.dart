import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/saved/data/saved_items_repository.dart';
import 'package:atcha/features/saved/domain/saved_item.dart';
import 'package:atcha/features/saved/presentation/saved_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';
import '../../helpers/routed.dart';

void main() {
  final t = trL10n;
  const prompt = 'Ömür boyu yalnızca biri olsa: kahvaltı mı, akşam yemeği mi?';

  Future<FakeSavedItemsRepository> pump(
    WidgetTester tester, {
    List<SavedItem>? items,
  }) async {
    final repo = FakeSavedItemsRepository(items: items);
    await pumpRouted(
      tester,
      path: '/saved',
      screen: const SavedScreen(),
      overrides: [savedItemsRepositoryProvider.overrideWithValue(repo)],
    );
    return repo;
  }

  testWidgets('a kept reveal: the question once, both answers, the count; '
      'opening it leads to that answer', (tester) async {
    await pump(tester);
    expect(find.text(t.savedTitle), findsOneWidget, reason: 'one title');
    expect(find.text(t.savedCount(1)), findsOneWidget);
    expect(find.textContaining(prompt), findsOneWidget);
    expect(find.textContaining('Kahvaltı'), findsWidgets);

    await tester.ensureVisible(find.text(t.savedOpen));
    await tester.tap(find.text(t.savedOpen));
    await tester.pumpAndSettle();
    expect(find.text('at /answer/item-1'), findsOneWidget);
  });

  testWidgets('forgetting one leaves an undo in its place; undo saves it '
      'again', (tester) async {
    // Revealed, so the server takes it back.
    final repo = (await pump(tester))..savable = {'item-1'};
    await tester.tap(find.bySemanticsLabel(t.savedUnsave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(repo.calls, [('item-1', false)]);
    expect(find.textContaining(prompt), findsNothing);
    expect(find.text(t.savedEmptyTitle), findsNothing, reason: 'undo first');

    await tester.tap(find.text(t.savedUndo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(repo.calls.last, ('item-1', true));
    expect(find.textContaining(prompt), findsOneWidget);
  });

  testWidgets('nothing kept yet: an empty page that says what lands here', (
    tester,
  ) async {
    await pump(tester, items: []);
    expect(find.text(t.savedEmptyTitle), findsOneWidget);
    expect(find.text(t.savedCount(0)), findsNothing);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    final repo = FakeSavedItemsRepository()
      ..listFailure = const OfflineFailure();
    await pumpRouted(
      tester,
      path: '/saved',
      screen: const SavedScreen(),
      overrides: [savedItemsRepositoryProvider.overrideWithValue(repo)],
    );
    expect(find.text(t.commonRetry), findsOneWidget);
    repo.listFailure = null;
    await tester.tap(find.text(t.commonRetry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining(prompt), findsOneWidget);
  });
}
