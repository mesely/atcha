// The real app against the screenshot world (in-memory fakes, no network),
// for looking at screens on a simulator. Nobody has to touch it: write a
// route into /tmp/atcha_sim_route ("go /discuss", "push /play/themes") and
// the app goes there within a second.
//
//   flutter run -d <simulator> -t tool/showcase/manual.dart
//   echo "push /play/themes" > /tmp/atcha_sim_route
import 'dart:async';
import 'dart:io';

import 'package:atcha/app/app.dart';
import 'package:atcha/app/router.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../screens_test/support/fixture_http.dart';
import '../../screens_test/support/world.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final tmp = await getTemporaryDirectory();
  final photos = Directory('${tmp.path}/photos')..createSync(recursive: true);
  HttpOverrides.global = FixtureHttpOverrides(photos);
  final world = ScreenWorld.couple();
  final overrides = await world.overrides();
  runApp(
    ProviderScope(overrides: overrides, child: const _Remote(AtchaApp())),
  );
}

class _Remote extends ConsumerStatefulWidget {
  const _Remote(this.child);

  final Widget child;

  @override
  ConsumerState<_Remote> createState() => _RemoteState();
}

class _RemoteState extends ConsumerState<_Remote> {
  static const _file = '/tmp/atcha_sim_route';
  Timer? _timer;
  String _last = '';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 600), (_) => _poll());
  }

  void _poll() {
    try {
      final f = File(_file);
      if (!f.existsSync()) return;
      final text = f.readAsStringSync().trim();
      if (text.isEmpty || text == _last) return;
      _last = text;
      final parts = text.split(' ');
      final router = ref.read(routerProvider);
      if (parts.first == 'push') {
        unawaited(router.push<void>(parts.last));
      } else if (parts.first == 'back') {
        if (router.canPop()) router.pop();
      } else {
        router.go(parts.last);
      }
    } on Object {
      // Nothing to do: the next poll tries again.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
