import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/discussion_result.dart';
import 'package:atcha/features/discuss/presentation/widgets/result_faces.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/presentation/widgets/rank_compare.dart';
import 'package:atcha/features/question/presentation/widgets/reveal_ceremony.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

Map<String, Object?> _item(
  String id, {
  required Map<String, Object?> mine,
  required Map<String, Object?> partner,
  String format = 'text',
}) => {
  'id': id,
  'activity_id': 'a1',
  'format': format,
  'mode': 'match',
  'prompt': {'tr': 'Soru $id'},
  'options': const [
    {
      'id': 'a',
      'label': {'tr': 'Kısa'},
    },
    {
      'id': 'b',
      'label': {'tr': 'Akşam eve dönmeden önce bir yerde çay içmek'},
    },
  ],
  'mine': mine,
  'partner': partner,
  'partner_answered': true,
  'revealed': true,
};

DiscussionDetail _detail(List<Map<String, Object?>> items) =>
    DiscussionDetail.fromJson({
      'id': 'a1',
      'kind': items.length > 1 ? 'game' : 'daily',
      'category': items.length > 1 ? 'game' : 'question',
      'total': items.length,
      'my_answered': items.length,
      'partner_answered': items.length,
      'revealed': items.length,
      'can_discuss': true,
      'message_count': 0,
      'prompt': items.first['prompt'],
      'items': items,
      'messages': const [],
    });

const _long =
    'Sabah geç kalkıp kahvaltıyı uzatmak, sonra sahilde yürüyüp akşam eve '
    'dönmeden bir yerde çay içmek ve gün batımını izlemek isterdim.';

void main() {
  late RitualEnv env;

  Future<void> pumpResult(
    WidgetTester t,
    DiscussionDetail detail, {
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
  }) async {
    env = RitualEnv();
    await env.init();
    await pumpScreen(
      t,
      env.scope(
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: DiscussionResult(
              detail: detail,
              myName: 'Selman',
              partnerName: 'Hilal',
            ),
          ),
        ),
      ),
      textScale: textScale,
      device: device,
    );
    await t.pumpAndSettle();
  }

  group('a face keeps its place whatever is said beside it', () {
    testWidgets(
      'answers short, long and mixed: the headers are the same size and the '
      'faces sit at their top',
      (t) async {
        final variants = [
          ('Evet.', 'Hayır.'),
          ('Evet.', _long),
          (_long, 'Hayır.'),
          (_long, _long),
        ];
        final headerHeights = <double>{};
        final faceOffsets = <double>{};
        final sizes = <double>{};
        for (final (mine, partner) in variants) {
          await pumpResult(
            t,
            _detail([
              _item('i1', mine: {'text': mine}, partner: {'text': partner}),
            ]),
          );
          final headers = find.byType(ResultVoiceHeader);
          expect(headers, findsNWidgets(2));
          for (var i = 0; i < 2; i++) {
            final header = headers.at(i);
            final face = find.descendant(
              of: header,
              matching: find.byType(SessionAvatar),
            );
            headerHeights.add(t.getSize(header).height);
            faceOffsets.add(t.getTopLeft(face).dy - t.getTopLeft(header).dy);
            sizes.add(t.getSize(face).height);
          }
        }
        expect(headerHeights, {ResultFace.voice}, reason: 'fixed region');
        expect(faceOffsets, {0.0}, reason: 'the face leads the region');
        expect(sizes, {ResultFace.voice}, reason: 'one size for a voice');
      },
    );

    testWidgets('a pair of short picks: the faces are level and the cards '
        'the same height', (t) async {
      await pumpResult(
        t,
        _detail([
          _item(
            'i1',
            format: 'choice',
            mine: {'choice': 'a'},
            partner: {'choice': 'b'},
          ),
        ]),
      );
      final faces = find.byType(SessionAvatar);
      expect(faces, findsNWidgets(2));
      expect(
        t.getTopLeft(faces.at(0)).dy,
        t.getTopLeft(faces.at(1)).dy,
        reason: 'level, though one answer is far longer',
      );
      final headers = find.byType(ResultVoiceHeader);
      final cardMine = find.ancestor(
        of: headers.at(0),
        matching: find.byType(Container),
      );
      final cardTheirs = find.ancestor(
        of: headers.at(1),
        matching: find.byType(Container),
      );
      // The nearest decorated container of each side is its card.
      expect(
        t.getSize(cardMine.first).height,
        t.getSize(cardTheirs.first).height,
      );
    });

    testWidgets('every row of a round: the two faces level, one small size', (
      t,
    ) async {
      await pumpResult(
        t,
        _detail([
          for (var i = 1; i <= 4; i++)
            _item(
              'i$i',
              format: 'choice',
              mine: {'choice': i.isEven ? 'a' : 'b'},
              partner: {'choice': i.isEven ? 'b' : 'a'},
            ),
        ]),
      );
      // The two faces of the pair above the round are another role.
      final faces = find.byWidgetPredicate(
        (w) => w is SessionAvatar && w.size == ResultFace.compact,
      );
      expect(faces, findsNWidgets(8));
      for (var row = 0; row < 4; row++) {
        final mine = faces.at(row * 2);
        final theirs = faces.at(row * 2 + 1);
        expect(t.getTopLeft(mine).dy, t.getTopLeft(theirs).dy);
        expect(t.getSize(mine).height, ResultFace.compact);
        expect(t.getSize(theirs).height, ResultFace.compact);
      }
    });

    testWidgets('large text on a compact phone: nothing breaks, faces hold', (
      t,
    ) async {
      await pumpResult(
        t,
        _detail([
          _item('i1', mine: {'text': 'Evet.'}, partner: {'text': _long}),
        ]),
        textScale: 2,
        device: AtchaDevice.small,
      );
      final header = find.byType(ResultVoiceHeader).first;
      final face = find.descendant(
        of: header,
        matching: find.byType(SessionAvatar),
      );
      expect(t.getTopLeft(face).dy, t.getTopLeft(header).dy);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('the pair over a result keeps a little air between them', (
    t,
  ) async {
    await pumpResult(
      t,
      _detail([
        _item('i1', mine: {'text': 'A'}, partner: {'text': 'B'}),
        _item('i2', mine: {'text': 'A'}, partner: {'text': 'B'}),
      ]),
    );
    // The duet is the first two 56-point faces on the page.
    final pair = find.byWidgetPredicate(
      (w) => w is SessionAvatar && w.size == ResultFace.pair,
    );
    expect(pair, findsNWidgets(2));
    final faces = [t.getRect(pair.at(0)), t.getRect(pair.at(1))]
      ..sort((a, b) => a.left.compareTo(b.left));
    final gap = faces[1].left - faces[0].right;
    expect(gap, inInclusiveRange(2, 10), reason: 'a little air, still a pair');
  });

  group('voices side by side stay balanced', () {
    testWidgets('a note on one answer does not make its card shorter or '
        'taller than the other', (t) async {
      env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: RevealCeremony(
                animate: false,
                sideBySide: true,
                yours: VoiceCard(
                  name: 'Selman',
                  label: 'Selman',
                  role: AvatarRole.you,
                  text: 'Kısa',
                  short: true,
                ),
                theirs: VoiceCard(
                  name: 'Hilal',
                  label: 'Hilal',
                  role: AvatarRole.partner,
                  text: 'Akşam eve dönmeden bir yerde çay içmek',
                  short: true,
                ),
                yoursNote: Text('Yağmur yağmazsa.'),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final cards = find.byType(VoiceCard);
      expect(
        t.getSize(cards.at(0)).height,
        t.getSize(cards.at(1)).height,
        reason: 'one height, whichever of you wrote a note',
      );
      final faces = find.byType(SessionAvatar);
      expect(t.getTopLeft(faces.at(0)).dy, t.getTopLeft(faces.at(1)).dy);
      // The note sits under its own card, not inside the pair.
      expect(
        t.getTopLeft(find.text('Yağmur yağmazsa.')).dy,
        greaterThanOrEqualTo(t.getBottomLeft(cards.at(0)).dy),
      );
    });

    testWidgets('two rankings share their rows, rank by rank', (t) async {
      env = RitualEnv();
      await env.init();
      final item = ActivityItem.fromJson(const {
        'id': 'rk1',
        'activity_id': 'a1',
        'format': 'rank',
        'mode': 'match',
        'prompt': {'tr': 'Sırala'},
        'options': [
          {
            'id': 'a',
            'label': {'tr': 'Kısa'},
          },
          {
            'id': 'b',
            'label': {'tr': 'Akşam eve dönmeden önce bir yerde çay içmek'},
          },
          {
            'id': 'c',
            'label': {'tr': 'Orta uzunlukta bir seçenek'},
          },
        ],
      });
      await pumpScreen(
        t,
        env.scope(
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: RankCompare(
                item: item,
                mine: const ['a', 'b', 'c'],
                theirs: const ['b', 'a', 'c'],
                myName: 'Selman',
                partnerName: 'Hilal',
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      // Rank 1: yours is short, your partner's long; both rows are as tall as
      // the taller, and begin at the same line. (Each label appears once per
      // list; the first of each is rank 1 of yours and rank 1 of theirs.)
      Rect rankRow(Finder label) => t.getRect(
        find
            .ancestor(
              of: label,
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration! as BoxDecoration).borderRadius ==
                        AtchaRadius.mdAll,
              ),
            )
            .first,
      );
      final mineOne = rankRow(find.text('Kısa').first);
      final theirsOne = rankRow(
        find.text('Akşam eve dönmeden önce bir yerde çay içmek').first,
      );
      expect(mineOne.top, theirsOne.top);
      expect(mineOne.height, theirsOne.height);
      expect(mineOne.width, theirsOne.width);
      // And the next rank starts under both.
      final mineTwo = rankRow(
        find.text('Akşam eve dönmeden önce bir yerde çay içmek').last,
      );
      expect(mineTwo.top, greaterThan(mineOne.bottom));
      expect(t.takeException(), isNull);
    });
  });
}
