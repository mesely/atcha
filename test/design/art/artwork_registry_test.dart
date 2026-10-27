import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/art/atcha_artwork_data.g.dart';
import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'art_assets_test.dart' show gameTypes;

/// The bespoke 1–56 art library: the semantic map (tool/assets/
/// asset_spec.json), the build manifest, the generated size table, the files
/// on disk, pubspec and the Flutter registry must all agree.
void main() {
  final spec =
      (jsonDecode(File('tool/assets/asset_spec.json').readAsStringSync())
              as Map<String, dynamic>)['entries']
          as List<dynamic>;
  final byId = {
    for (final e in spec.cast<Map<String, dynamic>>()) e['id'] as int: e,
  };
  final manifestFile = File('tool/assets/final_asset_manifest.json');
  final manifest = manifestFile.existsSync()
      ? ((jsonDecode(manifestFile.readAsStringSync())
                    as Map<String, dynamic>)['entries']
                as List<dynamic>)
            .cast<Map<String, dynamic>>()
      : const <Map<String, dynamic>>[];
  final built = [
    for (final e in manifest)
      if (e['output_info'] != null) e,
  ];
  const variants = AtchaThemeVariant.values;

  group('semantic map', () {
    // The library grows (80 in 1.0.4, 104 since 1.0.5); IDs stay contiguous.
    final count = byId.length;
    test('IDs 1–N each belong to exactly one concept and theme', () {
      expect(byId.keys.toSet(), {for (var i = 1; i <= count; i++) i});
      final ids = [
        for (final a in AtchaArtwork.values) ...[a.redId, a.sunId],
      ];
      expect(ids.length, count);
      expect(ids.toSet(), {for (var i = 1; i <= count; i++) i});
      for (final a in AtchaArtwork.values) {
        expect(a.redId.isOdd, isTrue, reason: '$a: BORDO IDs are odd');
      }
    });

    test('the registry resolves each concept to the spec file per theme', () {
      for (final a in AtchaArtwork.values) {
        final red = byId[a.redId]!;
        final sun = byId[a.sunId]!;
        expect(red['theme'], 'red', reason: '#${a.redId}');
        expect(sun['theme'], 'sun', reason: '#${a.sunId}');
        expect(red['twin'], a.sunId, reason: '#${a.redId}');
        expect(sun['twin'], a.redId, reason: '#${a.sunId}');
        expect(red['key'], a.key, reason: '#${a.redId}');
        expect(sun['key'], a.key, reason: '#${a.sunId}');
        expect(red['category'], a.category.name, reason: '#${a.redId}');
        expect(a.assetFor(AtchaThemeVariant.red), red['output']);
        expect(a.assetFor(AtchaThemeVariant.yellow), sun['output']);
      }
    });

    test('production names are semantic: no vN, no source names', () {
      final semantic = RegExp(r'^assets/atcha/[a-z]+/[a-z_]+_(red|sun)\.webp$');
      final outputs = <String>{};
      for (final e in byId.values) {
        final out = e['output'] as String;
        expect(out, matches(semantic), reason: '#${e['id']}');
        expect(out, isNot(matches(RegExp(r'(^|[/_])\d+(v\d+)?\.'))));
        expect(out, isNot(matches(RegExp(r'v\d+\.webp$'))));
        expect(outputs.add(out), isTrue, reason: 'duplicate output $out');
      }
    });

    test('game families each get their own hero', () {
      final heroes = gameTypes.map(AtchaArtwork.forGameType).toList();
      expect(heroes, everyElement(isNotNull));
      expect(heroes.toSet().length, gameTypes.length);
      for (final h in heroes) {
        expect(h!.category, AtchaArtworkCategory.games);
      }
      expect(AtchaArtwork.forGameType('guides'), isNull);
      expect(AtchaArtwork.forGameType(null), isNull);
    });
  });

  group('build outputs', () {
    test('the size table is exactly the manifest outputs', () {
      expect(atchaArtworkSizes, {
        for (final e in built)
          e['output'] as String: (
            (e['output_info'] as Map)['width'] as int,
            (e['output_info'] as Map)['height'] as int,
          ),
      });
      // ignore: avoid_print
      print('art library: ${built.length}/${byId.length} built');
    });

    test(
      'every built file exists, is bundled and decodes at its size',
      () async {
        for (final MapEntry(key: path, value: size)
            in atchaArtworkSizes.entries) {
          expect(File(path).existsSync(), isTrue, reason: path);
          final data = await rootBundle.load(path);
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
          );
          final frame = await codec.getNextFrame();
          expect((frame.image.width, frame.image.height), size, reason: path);
          expect(
            frame.image.width <= 1440 && frame.image.height <= 1440,
            isTrue,
            reason: '$path: production art is capped at 1440 px',
          );
          frame.image.dispose();
          codec.dispose();
        }
      },
    );

    test('no orphan or stray files under assets/atcha', () {
      final dir = Directory('assets/atcha');
      final onDisk = dir.existsSync()
          ? dir
                .listSync(recursive: true)
                .whereType<File>()
                .map((f) => f.path.replaceAll(r'\', '/'))
                .where((p) => !p.endsWith('/.gitkeep'))
                // The scene catalog has its own manifests and tests.
                .where((p) => !p.startsWith('assets/atcha/catalog/'))
                // The brand pair is built by tool/v109/art/build_pair.py.
                .where((p) => !p.startsWith('assets/atcha/cast/'))
                .where((p) => !p.startsWith('assets/atcha/avatars/'))
                // The Atölye icons and paper-cut objects are exported by
                // tool/v111/export_atolye_assets.py; the next test holds them.
                .where((p) => !p.startsWith('assets/atcha/icons/'))
                .where((p) => !p.startsWith('assets/atcha/objects/'))
                .toSet()
          : <String>{};
      expect(onDisk, atchaArtworkSizes.keys.toSet());
    });

    test(
      'the Atölye icons and objects on disk are the ones the code names',
      () {
        List<String> names(String dir) =>
            Directory(dir)
                .listSync()
                .whereType<File>()
                .map((f) => f.uri.pathSegments.last)
                .toList();
        final source = File('lib/design/atolye/at_icon.dart')
            .readAsStringSync();
        final named = RegExp(r"static const String \w+ = '([a-z_]+)';")
            .allMatches(source)
            .map((m) => '${m[1]}.svg')
            .toSet();
        // `blob_*` are the tab shapes AtIcon lays behind an icon.
        final icons = names('assets/atcha/icons')
            .where((n) => !n.startsWith('blob_'))
            .toSet();
        expect(
          icons,
          named,
          reason: 'an icon file with no name, or the reverse',
        );
        expect(
          names('assets/atcha/icons')
              .where((n) => n.startsWith('blob_'))
              .length,
          5,
        );
        expect(names('assets/atcha/objects').toSet(), {
          for (final n in AtObjects.names)
            for (final h in AtHue.values) '${n}_${h.name}.webp',
        });
      },
    );

    test('red and sun twins are built together and share a shape', () {
      for (final a in AtchaArtwork.values) {
        final red = a.sizeFor(AtchaThemeVariant.red);
        final sun = a.sizeFor(AtchaThemeVariant.yellow);
        expect(
          red == null,
          sun == null,
          reason: '$a: one theme built without its twin',
        );
        if (red == null || sun == null) continue;
        final ra = red.width / red.height;
        final sa = sun.width / sun.height;
        expect(
          (ra - sa).abs() / ra,
          lessThan(0.03),
          reason: '$a: twins differ in aspect ($ra vs $sa)',
        );
      }
    });

    test('no duplicate outputs, no source chosen twice', () {
      final outHashes = <String>{};
      final srcHashes = <String>{};
      for (final e in built) {
        final out = (e['output_info'] as Map)['sha256'] as String;
        expect(outHashes.add(out), isTrue, reason: '#${e['id']} output');
        final src = (e['source'] as Map?)?['sha256'] as String?;
        expect(src, isNotNull, reason: '#${e['id']} has no recorded source');
        expect(srcHashes.add(src!), isTrue, reason: '#${e['id']} source');
      }
    });

    test('built bytes match the manifest', () {
      for (final e in built) {
        final file = File(e['output'] as String);
        expect(
          file.lengthSync(),
          (e['output_info'] as Map)['bytes'],
          reason: '${e['output']} changed since the build',
        );
      }
    });

    test('the manifest records file names only, never local paths', () {
      if (!manifestFile.existsSync()) return;
      final text = manifestFile.readAsStringSync();
      for (final leak in ['Downloads', '/Users/', '/home/', r'C:\']) {
        expect(text, isNot(contains(leak)), reason: 'manifest leaks $leak');
      }
      for (final e in built) {
        final file = (e['source'] as Map)['file'] as String;
        if ((e['id'] as int) > 56) {
          expect(
            file,
            matches(
              RegExp(
                r'^(date|guide|topic)_[a-z_]+_(bordo|gunes)\.png$|^[a-z0-9_]+_(bordo|gunes)\.(jpeg|png)$',
              ),
            ),
          );
          continue;
        }
        expect(
          file,
          matches(
            RegExp(r'^\d{1,2}(v\d+)?\.(jpe?g|png|webp)$', caseSensitive: false),
          ),
        );
        expect(file, startsWith('${e['id']}'), reason: '#${e['id']}: $file');
      }
    });

    test('pubspec bundles every art folder that has files', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final categories = {
        for (final path in atchaArtworkSizes.keys) path.split('/')[2],
      };
      for (final c in categories) {
        expect(pubspec, contains('- assets/atcha/$c/'), reason: c);
      }
    });

    test('no code or config points at a local source folder', () {
      final roots = [Directory('lib'), Directory('assets')];
      for (final root in roots) {
        for (final f in root.listSync(recursive: true).whereType<File>()) {
          if (!(f.path.endsWith('.dart') || f.path.endsWith('.json'))) continue;
          final text = f.readAsStringSync();
          expect(text, isNot(contains('Downloads/')), reason: f.path);
        }
      }
      expect(
        File('pubspec.yaml').readAsStringSync(),
        isNot(contains('Downloads')),
      );
    });
  });

  group('AtchaArt', () {
    Widget host(Widget child, {AtchaThemeVariant v = AtchaThemeVariant.red}) =>
        MaterialApp(
          theme: buildAtchaTheme(v),
          home: Scaffold(body: Center(child: child)),
        );

    AtchaArtwork? unbuilt() {
      for (final a in AtchaArtwork.values) {
        if (!a.isBuilt(AtchaThemeVariant.red)) return a;
      }
      return null;
    }

    testWidgets('an unbuilt concept shows its fallback', (tester) async {
      final a = unbuilt();
      if (a == null) return; // Every concept is built: nothing to fall back.
      await tester.pumpWidget(
        host(AtchaArt(a, fallback: const Text('fallback'))),
      );
      expect(find.text('fallback'), findsOneWidget);
    });

    testWidgets('it reserves its shape and is decorative by default', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final v in variants) {
        await tester.pumpWidget(
          host(const AtchaArt(AtchaArtwork.welcome, width: 300), v: v),
        );
        await tester.pump();
        final box = tester.getSize(find.byType(AtchaArt));
        expect(box.width, 300);
        expect(
          box.height,
          closeTo(300 / AtchaArtwork.welcome.aspectFor(v), 0.5),
        );
        expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('a label makes it a described image', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const AtchaArt(
            AtchaArtwork.welcome,
            width: 200,
            semanticLabel: 'İki ayrı form',
          ),
        ),
      );
      await tester.pump();
      expect(find.bySemanticsLabel('İki ayrı form'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('maxHeight caps it and keeps the shape', (tester) async {
      await tester.pumpWidget(
        host(const AtchaArt(AtchaArtwork.premiumHero, maxHeight: 80)),
      );
      await tester.pump();
      final box = tester.getSize(find.byType(AtchaArt));
      expect(box.height, lessThanOrEqualTo(80.5));
      expect(
        box.width / box.height,
        closeTo(
          AtchaArtwork.premiumHero.aspectFor(AtchaThemeVariant.red),
          0.02,
        ),
      );
    });

    test('decode width rounds up to a shared bucket, never past the file', () {
      for (final a in AtchaArtwork.values) {
        for (final v in variants) {
          final p = atchaArtworkImage(a, v, physicalWidth: 500) as ResizeImage;
          final max = a.sizeFor(v)?.width.round() ?? 1440;
          expect(p.width, 540 <= max ? 540 : max, reason: '$a $v');
          expect((p.imageProvider as AssetImage).assetName, a.assetFor(v));
        }
      }
    });
  });
}
