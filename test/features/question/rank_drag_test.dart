import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/presentation/widgets/hearts_rank.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

ActivityItem _item() => ActivityItem.fromJson(const {
  'id': 'rk1',
  'activity_id': 'a1',
  'format': 'rank',
  'mode': 'match',
  'prompt': {'tr': 'Bir günü güzel yapan şeyleri sırala'},
  'options': [
    {
      'id': 'a',
      'label': {'tr': 'Sabah güzel bir selam'},
    },
    {
      'id': 'b',
      'label': {'tr': 'Gün içinde küçük bir mesaj'},
    },
    {
      'id': 'c',
      'label': {'tr': 'Akşam baş başa vakit'},
    },
    {
      'id': 'd',
      'label': {'tr': 'Gece sarılarak uyumak'},
    },
  ],
});

void main() {
  testWidgets('a row is grabbed by its handle and dragged to its place', (
    tester,
  ) async {
    List<String>? order;
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: RankComposer(
            item: _item(),
            value: const ['a', 'b', 'c', 'd'],
            onChanged: (v) => order = v,
          ),
        ),
      ),
    );
    final handle = find.byKey(const ValueKey('rank-handle-a'));
    expect(handle, findsOneWidget);
    // No long press: touching the handle and moving is enough.
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveBy(const Offset(0, 70));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 70));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(order, isNotNull);
    expect(order!.first, isNot('a'), reason: 'the first row moved down');
    expect(order!.indexOf('a'), greaterThan(0));
  });
}
