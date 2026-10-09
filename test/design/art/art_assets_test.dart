import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/art/art_licenses.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

/// The art-key vocabulary shared with the backend (date ideas' `art`).
const artKeys = [
  'coffee', 'tea', 'breakfast', 'cooking', 'pizza', 'dessert', 'wine', //
  'picnic', 'sunset', 'stars', 'moon', 'beach', 'mountain', 'forest',
  'bike', 'walk', 'train', 'car', 'map', 'museum', 'theatre', 'film',
  'music', 'dance', 'book', 'letter', 'camera', 'plant', 'candle',
  'boardgame', 'puzzle', 'sport', 'bath', 'videocall', 'gift', 'balloon',
  'sparkles', 'home', 'tent', 'flower', 'palette', 'market',
];

const packIds = [
  'gunluk', 'eglenceli', 'romantik', 'anilar', 'derin', 'iletisim', //
  'birlikte_yasam', 'sosyal_hayat', 'uzak_mesafe', 'gelecek', 'para', 'aile',
  'kariyer', 'evlilik', 'kiskanclik', 'flortoz', 'kayin_aile', 'sinirlar',
  'bizim_evde', 'dugun_nisan', 'gelenek_degerler', 'para_hayat',
];

const gameTypes = [
  'predict', 'who_more', 'would_you_rather', 'this_or_that', //
  'what_would_you_do', 'red_green', 'guess',
];

const guideCategories = [
  'conversation', 'appreciation', 'communication', 'trust', 'repair', //
  'ritual',
];

const dateKinds = ['birthday', 'anniversary', 'first_date', 'moving', 'custom'];

const dailyKinds = [
  'question', 'prediction', 'would_you_rather', 'check_in', //
  'memory_prompt', 'tiny_challenge', 'conversation_prompt',
];

const reactions = ['heart', 'me_too', 'didnt_know', 'lets_talk'];

enum _FakeDateKind { birthday }

void main() {
  group('asset files', () {
    test('every AtchaObject loads as a 256 px PNG', () async {
      for (final o in AtchaObject.values) {
        final data = await rootBundle.load(o.assetPath);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 256, reason: o.assetPath);
        expect(frame.image.height, 256, reason: o.assetPath);
        frame.image.dispose();
        codec.dispose();
      }
    });

    test('every object file on disk has an enum value', () {
      final files = Directory('assets/art/objects')
          .listSync()
          .map((e) => e.uri.pathSegments.last)
          .where((n) => n.endsWith('.png'))
          .toSet();
      final known = AtchaObject.values.map((o) => '${o.file}.png').toSet();
      expect(files, known);
      expect(AtchaObject.values.length, inInclusiveRange(70, 100));
    });

    test('every AtchaAnimation parses as a Lottie composition', () async {
      for (final a in AtchaAnimation.values) {
        final data = await rootBundle.load(a.assetPath);
        final composition = await LottieComposition.fromBytes(
          data.buffer.asUint8List(),
        );
        expect(
          composition.duration,
          greaterThan(Duration.zero),
          reason: a.assetPath,
        );
      }
      final files = Directory('assets/art/lottie')
          .listSync()
          .map((e) => e.uri.pathSegments.last)
          .toSet();
      expect(files, AtchaAnimation.values.map((a) => '${a.file}.json').toSet());
    });

    test(
      'every AtchaIllustration exists, matches its size and compiles',
      () async {
        for (final s in AtchaIllustration.values) {
          final source = await rootBundle.loadString(s.assetPath);
          final viewBox = RegExp(r'viewBox="0 0 (\d+) (\d+)"')
              .firstMatch(source);
          expect(viewBox, isNotNull, reason: s.assetPath);
          expect(
            double.parse(viewBox!.group(1)!),
            s.size.width,
            reason: s.assetPath,
          );
          expect(
            double.parse(viewBox.group(2)!),
            s.size.height,
            reason: s.assetPath,
          );
          // Only features flutter_svg renders faithfully.
          expect(source, isNot(contains('<filter')), reason: s.assetPath);
          expect(source, isNot(contains('<mask')), reason: s.assetPath);
          final picture = await vg.loadPicture(SvgStringLoader(source), null);
          expect(picture.size, s.size, reason: s.assetPath);
          picture.picture.dispose();
        }
        final files = Directory('assets/art/scenes')
            .listSync()
            .map((e) => e.uri.pathSegments.last)
            .toSet();
        expect(
          files,
          AtchaIllustration.values.map((s) => '${s.file}.svg').toSet(),
        );
      },
    );
  });

  test('grain texture loads', () async {
    final data = await rootBundle.load(AtchaGrain.assetPath);
    expect(data.lengthInBytes, greaterThan(0));
  });

  group('mappings', () {
    void expectDistinctFromFallback(
      List<String> ids,
      AtchaObject Function(String) map,
      AtchaObject fallback, {
      Set<String> allowFallback = const {},
    }) {
      for (final id in ids) {
        if (allowFallback.contains(id)) continue;
        expect(map(id), isNot(fallback), reason: '$id is not mapped');
      }
      expect(map('definitely_unknown'), fallback);
    }

    test('every art key has its own object', () {
      expectDistinctFromFallback(
        artKeys,
        AtchaObject.forArtKey,
        AtchaObject.sparkles,
        allowFallback: {'sparkles'},
      );
      expect(AtchaObject.forArtKey('sparkles'), AtchaObject.sparkles);
      expect(AtchaObject.forArtKey(null), AtchaObject.sparkles);
      expect(artKeys.map(AtchaObject.forArtKey).toSet().length, artKeys.length);
    });

    test('every pack has its own object', () {
      expectDistinctFromFallback(
        packIds,
        AtchaObject.forPack,
        AtchaObject.thoughtBalloon,
      );
      expect(packIds.map(AtchaObject.forPack).toSet().length, packIds.length);
    });

    test('game families, guides, dates, daily formats and reactions', () {
      expectDistinctFromFallback(
        gameTypes,
        AtchaObject.forGameType,
        AtchaObject.gameDie,
      );
      expect(
        gameTypes.map(AtchaObject.forGameType).toSet().length,
        gameTypes.length,
      );
      expect(AtchaObject.forGameType('red_green'), AtchaObject.redFlag);

      expectDistinctFromFallback(
        guideCategories,
        AtchaObject.forGuideCategory,
        AtchaObject.speechBalloon,
        allowFallback: {'communication'},
      );

      expectDistinctFromFallback(
        dateKinds,
        AtchaObject.forDateKind,
        AtchaObject.spiralCalendar,
        allowFallback: {'custom'},
      );
      expect(
        AtchaObject.forDateKind(_FakeDateKind.birthday),
        AtchaObject.birthdayCake,
      );
      expect(AtchaObject.forDateKind('firstDate'), AtchaObject.heartWithArrow);

      expectDistinctFromFallback(
        dailyKinds,
        AtchaObject.forDailyKind,
        AtchaObject.thoughtBalloon,
        allowFallback: {'question'},
      );

      expectDistinctFromFallback(
        reactions,
        AtchaObject.forReaction,
        AtchaObject.redHeart,
        allowFallback: {'heart'},
      );
      expect(reactions.map(AtchaObject.forReaction).toSet().length, 4);
      expect(reactions.map(AtchaAnimation.forReaction).toSet().length, 4);
    });
  });

  group('widgets', () {
    Widget host(Widget child, {bool reduceMotion = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );

    testWidgets('ArtObject is decorative unless labelled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(const ArtObject(AtchaObject.camera)));
      expect(find.bySemanticsLabel(RegExp('.')), findsNothing);

      await tester.pumpWidget(
        host(const ArtObject(AtchaObject.camera, semanticLabel: 'Kamera')),
      );
      expect(find.bySemanticsLabel('Kamera'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AtchaLottie shows the 3D object under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AtchaLottie(AtchaAnimation.partyPopper, size: 40),
          reduceMotion: true,
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        AtchaObject.partyPopper.assetPath,
      );
      expect(find.byType(LottieBuilder), findsNothing);
    });

    testWidgets('AtchaLottie plays the animation otherwise', (tester) async {
      await tester.pumpWidget(
        host(const AtchaLottie(AtchaAnimation.heart, size: 40)),
      );
      expect(find.byType(LottieBuilder), findsOneWidget);
      expect(tester.getSize(find.byType(AtchaLottie)), const Size(40, 40));
    });

    testWidgets('AtchaScene keeps its aspect ratio before it loads', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const AtchaScene(AtchaIllustration.onboardingDaily, width: 180)),
      );
      expect(tester.getSize(find.byType(AtchaScene)), const Size(180, 160));
      expect(find.byType(SvgPicture), findsOneWidget);
    });

    testWidgets('AtchaRevealMotif paints every stage', (tester) async {
      for (final t in [0.0, 0.5, 1.0]) {
        await tester.pumpWidget(host(AtchaRevealMotif(progress: t)));
        expect(tester.takeException(), isNull);
      }
      expect(
        tester.getSize(find.byType(AtchaRevealMotif)),
        AtchaMotifLayers.canvas,
      );
    });
  });

  test('licenses are registered once with attribution', () async {
    registerArtLicenses();
    registerArtLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    final fluent = entries.where(
      (e) => e.packages.contains('Fluent Emoji (Microsoft)'),
    );
    final noto = entries.where(
      (e) => e.packages.contains('Noto Emoji Animation (Google)'),
    );
    expect(fluent, hasLength(1));
    expect(noto, hasLength(1));
    expect(fluentEmojiLicense, contains('MIT License'));
    expect(notoEmojiAnimationAttribution, contains('CC BY 4.0'));
  });
}
