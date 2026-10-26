import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/presentation/widgets/rank_compare.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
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
  testWidgets('a ranking shows both orders rank by rank, you left, '
      'your partner right', (t) async {
    final env = RitualEnv();
    await env.init();
    await pumpScreen(
      t,
      ProviderScope(
        overrides: env.overrides,
        child: Scaffold(
          backgroundColor: const Color(0xFF3B0F26),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: RankCompare(
                item: _item(),
                mine: const ['c', 'a', 'd', 'b'],
                theirs: const ['c', 'd', 'a', 'b'],
                myName: 'Selman',
                partnerName: 'Hilal',
              ),
            ),
          ),
        ),
      ),
      forGolden: true,
    );
    await t.pump();
    expect(find.text('Selman'), findsOneWidget);
    expect(find.text('Hilal'), findsOneWidget);
    expect(find.text('Akşam baş başa vakit'), findsNWidgets(2));
    // Both put "Akşam baş başa vakit" first and "Gün içinde…" last: two
    // agreeing rows in each column.
    final left = t.getTopLeft(find.text('Selman')).dx;
    final right = t.getTopLeft(find.text('Hilal')).dx;
    expect(left, lessThan(right));
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/rank_compare.png'),
    );
    debugDisableShadows = true;
  });
}
