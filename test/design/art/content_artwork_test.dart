import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

DateIdea idea(Set<IdeaTag> tags, [String? art]) => DateIdea(
  id: 'canonical',
  title: LocalizedText.fromJson(const {'tr': 'Same title for every category'}),
  body: LocalizedText.fromJson(const {'tr': ''}),
  tags: tags,
  art: art,
);
void main() {
  test('all eight date mappings use canonical facets/keys, not titles', () {
    final cases = [
      (idea({IdeaTag.evde}), AtchaArtwork.dateEvde),
      (idea({IdeaTag.disarida}), AtchaArtwork.dateDisarida),
      (idea({IdeaTag.yemek}), AtchaArtwork.dateYemek),
      (idea({IdeaTag.kultur}), AtchaArtwork.dateKulturSanat),
      (idea({IdeaTag.disarida}, 'mountain'), AtchaArtwork.dateDoga),
      (idea({IdeaTag.romantik}), AtchaArtwork.dateRomantik),
      (idea({IdeaTag.ucretsiz}), AtchaArtwork.dateUcretsizBasit),
      (idea({IdeaTag.uzakMesafe}), AtchaArtwork.dateUzakMesafe),
    ];
    for (final c in cases) {
      expect(dateIdeaArtwork(c.$1), c.$2);
    }
    expect(
      dateIdeaArtwork(idea({IdeaTag.disarida}, 'tennis')),
      AtchaArtwork.dateDisarida,
    );
    expect(
      dateIdeaArtwork(idea({IdeaTag.romantik}, 'bath')),
      AtchaArtwork.dateDinlenmek,
    );
    expect(
      dateIdeaArtwork(idea({IdeaTag.kultur}, 'book')),
      AtchaArtwork.dateKitap,
    );
    expect(
      dateIdeaArtwork(idea({IdeaTag.evde}, 'dice')),
      AtchaArtwork.dateOyun,
    );
    expect(dateIdeaArtwork(idea({})), AtchaArtwork.ideasHero);
  });
  test(
    'every journey has a visible cover from the approved journey family',
    () {
      expect(
        guideArtwork(
          'g_v103_once_anla',
          GuideCategory.communication,
          'sparkles',
        ),
        AtchaArtwork.guideSohbet,
      );
      expect(
        guideArtwork('g_gunun_sonunda', GuideCategory.ritual, 'moon'),
        AtchaArtwork.guideAksamRitueli,
      );
      expect(
        guideArtwork('g_bes_yil_sonra', GuideCategory.conversation, 'mountain'),
        AtchaArtwork.guideHayallerGelecek,
      );
      expect(
        guideArtwork('g_tartismadan_sonra', GuideCategory.repair, 'tea'),
        AtchaArtwork.guideOnarim,
      );
      expect(
        guideArtwork('g_guvenebilirsin', GuideCategory.trust, 'candle'),
        AtchaArtwork.guideSohbet,
      );
    },
  );
  testWidgets(
    'theme switches the actual image provider and decode stays bounded',
    (tester) async {
      for (final theme in AtchaThemeVariant.values) {
        await pumpScreen(
          tester,
          const Center(child: AtchaArt(AtchaArtwork.dateEvde, width: 120)),
          variant: theme,
        );
        await tester.pumpAndSettle();
        final provider =
            tester.widget<Image>(find.byType(Image).first).image as ResizeImage;
        expect(
          (provider.imageProvider as AssetImage).assetName,
          AtchaArtwork.dateEvde.assetFor(theme),
        );
        expect(provider.width, lessThanOrEqualTo(360));
        expect(tester.getSize(find.byType(AtchaArt)), const Size(120, 120));
      }
    },
  );
}
