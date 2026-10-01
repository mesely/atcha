import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/preferences.dart';
import '../supabase/supabase_providers.dart';
import '../time/clock.dart';
import 'connectivity.dart';
import 'outbox.dart';

/// How long one RPC may take before it counts as a transient timeout.
const outboxSendTimeout = Duration(seconds: 20);

/// The app-wide outbox, wired to Supabase RPCs and flushed when the device
/// comes back online or the app returns to the foreground.
final outboxProvider = Provider<Outbox>((ref) {
  final rpc = ref.watch(rpcInvokerProvider);
  final outbox = Outbox(
    store: SharedPreferencesOutboxStore(ref.watch(sharedPreferencesProvider)),
    send: (function, params) =>
        rpc(function, params).timeout(outboxSendTimeout),
    clock: ref.watch(clockProvider),
    isOnline: () => ref.read(isOnlineProvider),
  );
  unawaited(outbox.flush());

  ref.listen(connectivityProvider, (previous, next) {
    if (next.value == true && previous?.value != true) {
      unawaited(outbox.flush(ignoreBackoff: true));
    }
  });
  final lifecycle = AppLifecycleListener(
    onResume: () => unawaited(outbox.flush(ignoreBackoff: true)),
  );

  ref.onDispose(() {
    lifecycle.dispose();
    outbox.dispose();
  });
  return outbox;
});
