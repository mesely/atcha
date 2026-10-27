import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/discussion_result.dart';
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

  /// The 28-point face heading an answer, and how far under its paper's top
  /// edge it sits.
  Finder voiceFaces() => find.byWidgetPredicate(
    (w) => w is SessionAvatar && w.size == 28,
    description: 'a voice face',
  );

  double offsetInPaper(WidgetTester t, Finder face) {
    final paper = find.ancestor(of: face, matching: find.byType(AtPaper));
    return t.getTopLeft(face).dy - t.getTopLeft(paper.first).dy;
  }

  group('a face keeps its place whatever is said beside it', () {
    testWidgets(
      'answers short, long and mixed: each face is one size and sits at the '
      'same place on its paper',
      (t) async {
        final variants = [
          ('Evet.', 'Hayır.'),
          ('Evet.', _long),
          (_long, 'Hayır.'),
          (_long, _long),
        ];
        // The two papers lean the other way from each other, so each side is
        // compared with itself.
        final offsets = [<double>{}, <double>{}];
        final sizes = <double>{};
        for (final (mine, partner) in variants) {
          await pumpResult(
            t,
            _detail([
              _item('i1', mine: {'text': mine}, partner: {'text': partner}),
            ]),
          );
          final faces = voiceFaces();
          expect(faces, findsNWidgets(2));
          for (var i = 0; i < 2; i++) {
            offsets[i].add(
              double.parse(offsetInPaper(t, faces.at(i)).toStringAsFixed(1)),
            );
            sizes.add(t.getSize(faces.at(i)).height);
          }
        }
        expect(offsets[0], hasLength(1), reason: 'yours leads its paper');
        expect(offsets[1], hasLength(1), reason: 'theirs leads its paper');
        expect(sizes, {28.0}, reason: 'one size for a voice');
      },
    );

    testWidgets('a pair of short picks: yours on the left, theirs on the '
        'right, one under the other', (t) async {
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
      final faces = voiceFaces();
      expect(faces, findsNWidgets(2));
      final mine = t.getRect(faces.at(0));
      final theirs = t.getRect(faces.at(1));
      // The two papers lean away from each other: yours starts at the left
      // edge of the page, your partner's ends at its right edge.
      final paperMine = t.getRect(
        find.ancestor(of: faces.at(0), matching: find.byType(AtPaper)).first,
      );
      final paperTheirs = t.getRect(
        find.ancestor(of: faces.at(1), matching: find.byType(AtPaper)).first,
      );
      expect(paperMine.left, lessThan(paperTheirs.left));
      expect(paperMine.bottom, lessThan(paperTheirs.bottom));
      expect(mine.top, lessThan(theirs.top));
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
      final faces = find.byWidgetPredicate(
        (w) => w is SessionAvatar && w.size == 20,
      );
      expect(faces, findsNWidgets(8));
      for (var row = 0; row < 4; row++) {
        final mine = faces.at(row * 2);
        final theirs = faces.at(row * 2 + 1);
        expect(t.getTopLeft(mine).dy, t.getTopLeft(theirs).dy);
        expect(t.getSize(mine).height, 20);
        expect(t.getSize(theirs).height, 20);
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
      final faces = voiceFaces();
      expect(faces, findsNWidgets(2));
      expect(
        offsetInPaper(t, faces.at(0)),
        closeTo(offsetInPaper(t, faces.at(1)), 12),
        reason: 'both lead their papers (which lean a little)',
      );
      expect(t.takeException(), isNull);
    });
  });
}
