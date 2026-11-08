// The real app against the screenshot world on a real phone: it visits the
// screens one after another, saves a picture of each and runs the overlap
// audit (art over text, text on art) on the phone's own pixels. For looking
// at the app on a device; never part of a release.
//
//   bash tool/v112/device_audit.sh          # builds, runs, copies the results
//
// Results land in the app's Documents/audit/: NN_name.png and report.txt.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/app/app.dart';
import 'package:atcha/app/router.dart';
import 'package:atcha/design/art/love.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../screens_test/support/fixture_http.dart';
import '../../screens_test/support/world.dart';
import '../../test/fakes/daily_faces_fixtures.dart';
import '../../test/fakes/showcase_fixtures.dart';
import '../../test/helpers/overlap_core.dart';

final _boundary = GlobalKey();

/// Every stop: a name for the file and where to go. [_rolls] says how many
/// times a decorated screen is visited again with its scenes rolled anew.
final _rolls = <String, int>{
  'today': 12,
  'kesfet': 4,
  'biz': 4,
  'birlikte': 3,
  'konus': 3,
  'konular': 2,
  'konu_para': 2,
};

final _stops = <(String, String)>[
  ('today', Routes.today),
  ('kesfet', Routes.play),
  ('konus', Routes.discuss),
  ('gecmis', Routes.memories),
  ('biz', Routes.us),
  ('birlikte', Routes.togetherPlaces),
  ('konular', Routes.themes),
  ('konu_romantik', Routes.theme('romantik')),
  ('konu_kariyer', Routes.theme('kariyer')),
  ('konu_para', Routes.theme('para')),
  ('fikirler', Routes.dateIdeas),
  ('kapsul', Routes.capsule),
  ('yil', Routes.year),
  ('kartpostallar', Routes.postcards),
  ('hatiralar', Routes.mementos),
  ('aylik', Routes.monthlyReview),
  ('onemli_gunler', Routes.importantDates),
  ('kaydedilenler', Routes.saved),
  ('bildirimler', Routes.inbox),
  ('ayarlar', Routes.settings),
  ('ayar_bildirim', Routes.notificationSettings),
  ('ayar_kisisel', Routes.personalization),
  ('ayar_guvenlik', Routes.safety),
  ('ayar_profil', Routes.profile),
  ('yolculuklar', Routes.guides),
  ('yolculuk', Routes.guide('g_gunun_sonunda')),
  ('sor', Routes.ask),
  ('icgoru', Routes.insights),
  ('haftanin_oyunu', Routes.weeklyGame),
  ('duello', Routes.duel),
  ('premium', Routes.premium(source: 'settings')),
  ('yeni_anı', Routes.newMemory),
  ('cevap_gunun_sorusu', Routes.answer(Showcase.dailyItemId)),
  (
    'cevap_secenek',
    Routes.answer(DailyFaces.itemId(DailyFaces.wouldYouRather)),
  ),
  ('cevap_olcek', Routes.answer(DailyFaces.itemId(DailyFaces.checkIn))),
  ('cevap_gorev', Routes.answer(DailyFaces.itemId(DailyFaces.tinyChallenge))),
  ('tur_eslesme', Routes.session(Showcase.roundId('this_or_that'))),
  ('tur_bayrak', Routes.session(Showcase.roundId('red_green'))),
  ('tur_kim_daha', Routes.session(Showcase.roundId('who_more'))),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final tmp = await getTemporaryDirectory();
  final photos = Directory('${tmp.path}/photos')..createSync(recursive: true);
  for (final name in const [
    'beach.jpg',
    'cat.jpg',
    'city_lights.jpg',
    'coffee.jpg',
    'mountains.jpg',
    'stars.jpg',
    'sunset_sea.jpg',
  ]) {
    try {
      final data = await rootBundle.load('screens_test/fixtures/photos/$name');
      File('${photos.path}/$name').writeAsBytesSync(data.buffer.asUint8List());
    } on Object {
      // A missing photo only shows a placeholder.
    }
  }
  HttpOverrides.global = FixtureHttpOverrides(photos);
  final world = ScreenWorld.couple();
  final overrides = await world.overrides();
  runApp(
    ProviderScope(
      overrides: overrides,
      child: RepaintBoundary(key: _boundary, child: const _Driver(AtchaApp())),
    ),
  );
}

class _Driver extends ConsumerStatefulWidget {
  const _Driver(this.child);

  final Widget child;

  @override
  ConsumerState<_Driver> createState() => _DriverState();
}

class _DriverState extends ConsumerState<_Driver> {
  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _log(String line) async {
    debugPrint(line);
    final dir = await getApplicationDocumentsDirectory();
    final out = Directory('${dir.path}/audit')..createSync(recursive: true);
    await File('${out.path}/report.txt')
        .writeAsString('$line\n', mode: FileMode.append);
  }

  Future<void> _run() async {
    await Future<void>.delayed(const Duration(seconds: 6));
    final dir = await getApplicationDocumentsDirectory();
    final out = Directory('${dir.path}/audit')..createSync(recursive: true);
    final view = ui.PlatformDispatcher.instance.views.first;
    await _log(
      'AUDIT start ${view.physicalSize} dpr=${view.devicePixelRatio} '
      'stops=${_stops.length}',
    );
    var n = 0;
    for (final (name, route) in _stops) {
      for (var roll = 0; roll < (_rolls[name] ?? 1); roll++) {
        n++;
        final label =
            '${n.toString().padLeft(2, '0')}_$name${roll == 0 ? '' : '_r$roll'}';
        try {
          if (roll == 0) {
            ref.read(routerProvider).go(route);
          } else {
            // The same screen again, its decorations rolled anew.
            loveReroll();
          }
          await Future<void>.delayed(const Duration(milliseconds: 2600));
          final boundary =
              _boundary.currentContext?.findRenderObject()
                  as RenderRepaintBoundary?;
          if (boundary == null) {
            await _log('$label: no boundary');
            continue;
          }
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          await File('${out.path}/$label.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          final findings = await auditArtOverText();
          await _log(
            findings.isEmpty
                ? '$label: ok'
                : '$label: OVERLAP ${findings.join(' | ')}',
          );
        } on Object catch (e) {
          await _log('$label: error $e');
        }
      }
    }
    await _log('AUDIT DONE');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
