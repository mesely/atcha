import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discuss_screen.dart';
import 'package:atcha/features/discuss/presentation/widgets/discussion_result.dart';
import 'package:atcha/features/notifications/presentation/widgets/activity_nudge.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/presentation/hub/theme_providers.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:atcha/features/question/data/set_evidence_repository.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_v103_repositories.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import '../question/set_evidence_test.dart' show evidence;
import 'continuation19_ui_test.dart' show capture;

DateIdea _idea(String id, String art, [Set<IdeaTag> tags = const {}]) =>
    DateIdea(
      id: id,
      title: const LocalizedText({'tr': 'Fikir'}),
      body: const LocalizedText({'tr': 'Açıklama'}),
      tags: tags,
      art: art,
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('rows pair dark with light and the columns stay even', () {
    const tones = {'a': .8, 'b': .75, 'c': .2, 'd': .7, 'e': .25, 'f': .2};
    final order = balancedOrder(tones.keys.toList(), (k) => tones[k]!);
    final rows = [for (var i = 0; i < 6; i += 2) order.sublist(i, i + 2)];
    for (final row in rows) {
      expect((tones[row[0]]! - tones[row[1]]!).abs(), greaterThan(.4));
    }
    final left = rows.fold<double>(0, (s, r) => s + tones[r[0]]!);
    final right = rows.fold<double>(0, (s, r) => s + tones[r[1]]!);
    expect((left - right).abs(), lessThan(.7));
    // Alike tones keep the catalog order.
    expect(balancedOrder([1, 2, 3, 4], (_) => .3), [1, 2, 3, 4]);
  });

  test('date ideas use their subject art; artless ideas are retired', () {
    expect(dateVisual(_idea('x', 'bike')), CatalogVisual.bicycle);
    expect(dateVisual(_idea('x', 'boardgame')), CatalogVisual.play);
    expect(dateVisual(_idea('x', 'letter')), CatalogVisual.journal);
    expect(dateVisual(_idea('x', 'gift')), CatalogVisual.gratitude);
    expect(dateVisual(_idea('x', 'train')), CatalogVisual.future);
    expect(dateVisual(_idea('x', 'map')), CatalogVisual.planning);
    expect(dateVisual(_idea('x', 'tea')), CatalogVisual.coffee);
    expect(
      dateVisual(_idea('x', 'dessert', {IdeaTag.uzakMesafe, IdeaTag.yemek})),
      CatalogVisual.food,
    );
    expect(
      dateVisual(_idea('di_ucretsiz_etkinlik', 'book')),
      CatalogVisual.calendar,
    );
    expect(retiredDateIdeas, {
      'di_tek_cicek',
      'di_bitki_buyutun',
      'di_kucuk_tohum_takas',
    });
  });

  for (final theme in AtchaThemeVariant.values) {
    testWidgets('topics ${theme.name}: no counts, balanced art', (
      tester,
    ) async {
      final catalog = PackCatalog.fromJson({
        'packs': [
          for (final e in [
            ('derin', 'Derin'),
            ('iletisim', 'İletişim'),
            ('gunluk', 'Günlük'),
            ('romantik', 'Romantik'),
            ('gelecek', 'Gelecek'),
            ('sosyal_hayat', 'Sosyal hayat'),
          ])
            {
              'id': e.$1,
              'title': {'tr': e.$2},
              'question_count': 12,
              'games': [],
            },
        ],
      });
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            packCatalogProvider.overrideWith((ref) async => catalog),
          ],
          child: const ThemesScreen(),
        ),
        variant: theme,
        captureBoundary: true,
      );
      await _settle(tester);
      // The tiles carry stars, not counts (each pack has 12 questions); the
      // short rounds below them have their own "5 soru · 3 dk" lines.
      expect(find.textContaining('12'), findsNothing);
      expect(find.byType(TopicMedal), findsNWidgets(6));
      await capture(tester, 'topics-mixed-${theme.name}');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'konuş ${theme.name}: a short header, a round button to add a topic',
      (tester) async {
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: await PlayKit().overrides(),
            child: const DiscussScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        await _settle(tester);
        final title = tester.getRect(find.text('Konuş'));
        expect(find.byKey(const ValueKey('discuss-art')), findsNothing);
        final add = tester.getRect(
          find.byKey(const ValueKey('konus-add-topic')),
        );
        expect(add.left, greaterThan(title.left));
        expect(add.center.dy, closeTo(title.center.dy, 24));
        await capture(tester, 'discuss-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('activity ${theme.name}: one evidence box above a centered '
        'Dürt', (tester) async {
      final repo = FakeSetEvidenceRepository()..rows['item'] = evidence();
      final detail = DiscussionDetail.fromJson(const {
        'id': 'activity',
        'kind': 'daily',
        'category': 'question',
        'total': 1,
        'my_answered': 1,
        'partner_answered': 0,
        'revealed': 0,
        'can_discuss': false,
        'items': [
          {
            'id': 'item',
            'format': 'text',
            'prompt': {'tr': 'Birlikte ne öğrendik?'},
            'mine': {'text': 'Birbirimizi dinlemeyi'},
            'revealed': false,
          },
        ],
        'messages': [],
      });
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            setEvidenceRepositoryProvider.overrideWithValue(repo),
          ],
          child: AtchaPage(
            children: [
              DiscussionResult(
                detail: detail,
                myName: 'Kullanıcı',
                partnerName: 'Partner',
              ),
            ],
          ),
        ),
        variant: theme,
        captureBoundary: true,
      );
      await _settle(tester);
      final box = find.byKey(const ValueKey('strengthen-item'));
      final nudge = find.byKey(const ValueKey('activity-nudge'));
      expect(box, findsOneWidget);
      expect(nudge, findsOneWidget);
      expect(find.text(evidence().citation), findsNothing);
      expect(
        tester.getRect(box).bottom,
        lessThanOrEqualTo(tester.getTopLeft(nudge).dy),
      );
      final page = tester.getRect(find.byType(ActivityNudge));
      expect(tester.getCenter(nudge).dx, closeTo(page.center.dx, 1));
      await capture(tester, 'activity-${theme.name}');
      expect(tester.takeException(), isNull);
    });
  }
}
