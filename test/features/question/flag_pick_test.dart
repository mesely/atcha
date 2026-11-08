// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:atcha/design/art/art.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/presentation/widgets/flag_pick.dart';
import 'package:atcha/features/together/presentation/notes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

ActivityItem _flags({String red = 'red', String green = 'green'}) =>
    ActivityItem.fromJson({
      'id': 'rg1',
      'activity_id': 'a1',
      'format': 'binary',
      'mode': 'match',
      'prompt': {'tr': 'Mesajı hemen yanıtlamak'},
      'options': [
        {
          'id': red,
          'label': {'tr': 'Kırmızı bayrak'},
        },
        {
          'id': green,
          'label': {'tr': 'Yeşil bayrak'},
        },
      ],
    });

void main() {
  group('flagOf', () {
    test('the options named red and green raise their flags', () {
      final item = _flags();
      expect(flagOf(item, const ChoiceAnswer('red')), 'red');
      expect(flagOf(item, const ChoiceAnswer('green')), 'green');
    });

    test('a Red/Green round with other ids goes by position', () {
      final item = _flags(red: 'a', green: 'b');
      expect(flagOf(item, const ChoiceAnswer('a')), isNull);
      expect(flagOf(item, const ChoiceAnswer('a'), redGreen: true), 'red');
      expect(flagOf(item, const ChoiceAnswer('b'), redGreen: true), 'green');
    });

    test(
      'Hangi Bayrak?: grey by id, and by position in a three-flag round',
      () {
        final item = ActivityItem.fromJson({
          'id': 'rg3',
          'activity_id': 'a1',
          'format': 'choice',
          'mode': 'match',
          'prompt': {'tr': 'Biri tartışmanın ortasında odadan çıkıyor.'},
          'options': [
            for (final id in ['a', 'b', 'c'])
              {
                'id': id,
                'label': {'tr': id},
              },
          ],
        });
        expect(flagOf(_flags(), const ChoiceAnswer('grey')), 'grey');
        expect(flagOf(item, const ChoiceAnswer('a'), redGreen: true), 'red');
        expect(flagOf(item, const ChoiceAnswer('b'), redGreen: true), 'grey');
        expect(flagOf(item, const ChoiceAnswer('c'), redGreen: true), 'green');
      },
    );

    test('anything else is not a flag', () {
      final item = _flags();
      expect(flagOf(item, null), isNull);
      expect(flagOf(item, const ScaleAnswer(3)), isNull);
      expect(flagOf(item, const ChoiceAnswer('x'), redGreen: true), isNull);
    });
  });

  testWidgets('a raised flag is the art, and reads as the option\'s words', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      const Center(
        child: FlagPick(flag: 'green', label: 'Yeşil bayrak'),
      ),
    );
    expect(find.byType(FlagArt), findsOneWidget);
    expect(find.text('Yeşil bayrak'), findsNothing, reason: 'no words on it');
    expect(find.bySemanticsLabel('Yeşil bayrak'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the grey flag is drawn as its own art', (tester) async {
    await pumpScreen(
      tester,
      const Center(
        child: FlagPick(flag: 'grey', label: 'Gri bayrak'),
      ),
    );
    final art = tester.widget<FlagArt>(find.byType(FlagArt));
    expect(art.grey, isTrue);
    expect(art.green, isFalse);
  });

  test('a revealed item carries its conversation line', () {
    final item = ActivityItem.fromJson({
      'id': 'rg4',
      'activity_id': 'a1',
      'format': 'choice',
      'mode': 'match',
      'prompt': {'tr': 'Biri tartışmanın ortasında odadan çıkıyor.'},
      'follow_up': {'tr': 'Ara vermek sana ne anlatır?'},
    });
    expect(item.followUp?.resolve('tr'), 'Ara vermek sana ne anlatır?');
    expect(item.withStatus(item.status).followUp, item.followUp);
  });

  testWidgets('the conversation line reads as an invitation under the card', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(child: TalkLine(text: 'Bizde çizgi nerede?')),
    );
    expect(find.text('Bizde çizgi nerede?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
