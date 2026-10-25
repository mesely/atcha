import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/realtime/broadcast_channels.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../session/presentation/session_controller.dart';

/// "Şu an buradayız": where your partner is in Atcha *right now*, coarsely.
///
/// Realtime Presence only, while the app is in the foreground: nothing is
/// stored, there is no "last seen", and the only thing shared is which
/// shared thing a phone has open ([PresenceSurface]). Either of you can
/// turn it off on your own phone (then you neither show nor see it).
@immutable
class PartnerHere {
  const PartnerHere({this.inApp = false, this.surface});

  /// Your partner has Atcha open.
  final bool inApp;

  /// The shared thing on their screen (an item, a round, a thread), if any.
  final String? surface;

  /// They are looking at the same [surface] you are.
  bool on(String surface) => inApp && this.surface == surface;

  static const away = PartnerHere();

  @override
  bool operator ==(Object other) =>
      other is PartnerHere && other.inApp == inApp && other.surface == surface;

  @override
  int get hashCode => Object.hash(inApp, surface);

  @override
  String toString() => 'PartnerHere($inApp, $surface)';
}

/// The names a phone may announce. Ids are the couple's own rows; nothing
/// the couple wrote is ever in them.
abstract final class PresenceSurface {
  static const app = 'app';
  static String item(String itemId) => 'item:$itemId';
  static String activity(String activityId) => 'activity:$activityId';
}

/// Where presence comes from. The app uses Supabase Realtime; tests and
/// builds without a client use [NoPresence].
abstract interface class PresenceSource {
  /// The partner's presence for [coupleId], announcing this phone as
  /// [userId] on [surface] (re-announced whenever [surface] emits).
  Stream<PartnerHere> watch({
    required String coupleId,
    required String userId,
    required ValueListenable<String?> surface,
  });
}

class NoPresence implements PresenceSource {
  const NoPresence();

  @override
  Stream<PartnerHere> watch({
    required String coupleId,
    required String userId,
    required ValueListenable<String?> surface,
  }) => Stream.value(PartnerHere.away);
}

/// One Presence channel per couple (`together:<couple id>`), keyed by user.
/// A phone in the background untracks itself, so "burada" means "has the app
/// open now", never "was here a while ago".
class SupabasePresenceSource implements PresenceSource {
  SupabasePresenceSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<PartnerHere> watch({
    required String coupleId,
    required String userId,
    required ValueListenable<String?> surface,
  }) {
    RealtimeChannel? channel;
    AppLifecycleListener? lifecycle;
    var joined = false;
    var foreground = true;
    late final StreamController<PartnerHere> out;

    PartnerHere read() {
      final c = channel;
      if (c == null) return PartnerHere.away;
      for (final state in c.presenceState()) {
        if (state.key == userId) continue;
        String? where;
        for (final p in state.presences) {
          where = p.payload['s'] as String? ?? where;
        }
        return PartnerHere(inApp: true, surface: where);
      }
      return PartnerHere.away;
    }

    void emit() {
      if (!out.isClosed) out.add(read());
    }

    Future<void> announce() async {
      final c = channel;
      if (c == null || !joined) return;
      final s = surface.value;
      if (!foreground || s == null) {
        await c.untrack();
      } else {
        await c.track({'s': s});
      }
    }

    void onSurface() => unawaited(announce());

    out = StreamController<PartnerHere>(
      onListen: () {
        final c = _client.channel(
          'together:$coupleId',
          opts: RealtimeChannelConfig(key: userId),
        );
        channel = c;
        c
          ..onPresenceSync((_) => emit())
          ..onPresenceJoin((_) => emit())
          ..onPresenceLeave((_) => emit())
          ..subscribe((status, _) {
            if (status == RealtimeSubscribeStatus.subscribed) {
              joined = true;
              unawaited(announce());
            } else if (status == RealtimeSubscribeStatus.closed ||
                status == RealtimeSubscribeStatus.channelError ||
                status == RealtimeSubscribeStatus.timedOut) {
              joined = false;
              if (!out.isClosed) out.add(PartnerHere.away);
            }
          });
        surface.addListener(onSurface);
        lifecycle = AppLifecycleListener(
          onHide: () {
            foreground = false;
            unawaited(announce());
          },
          onShow: () {
            foreground = true;
            unawaited(announce());
          },
        );
        out.add(PartnerHere.away);
      },
      onCancel: () async {
        surface.removeListener(onSurface);
        lifecycle?.dispose();
        final c = channel;
        channel = null;
        if (c != null) await _client.removeChannel(c);
      },
    );
    return out.stream;
  }
}

final presenceSourceProvider = Provider<PresenceSource>((ref) {
  try {
    return SupabasePresenceSource(ref.watch(supabaseClientProvider));
  } on Object {
    return const NoPresence();
  }
});

/// The device switch "Buradayken göster" (on unless turned off here).
class PresenceSharing extends Notifier<bool> {
  static const _key = 'together.presence.v1';

  @override
  bool build() {
    try {
      return ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;
    } on Object {
      return true;
    }
  }

  Future<void> set(bool on) async {
    state = on;
    try {
      await ref.read(sharedPreferencesProvider).setBool(_key, on);
    } on Object {
      // The switch still applies for this run.
    }
  }
}

final presenceSharingProvider = NotifierProvider<PresenceSharing, bool>(
  PresenceSharing.new,
);

/// What this phone has open, as a stack: a screen pushes its surface while
/// it is mounted ([PresenceScope]) and the one below comes back when it
/// closes. The app shell's base is [PresenceSurface.app].
class PresenceSurfaces extends ValueNotifier<String?> {
  PresenceSurfaces() : super(PresenceSurface.app);

  final _stack = <(Object, String)>[];

  void push(Object owner, String surface) {
    _stack
      ..removeWhere((e) => e.$1 == owner)
      ..add((owner, surface));
    value = surface;
  }

  void pop(Object owner) {
    _stack.removeWhere((e) => e.$1 == owner);
    value = _stack.isEmpty ? PresenceSurface.app : _stack.last.$2;
  }
}

final presenceSurfacesProvider = Provider<PresenceSurfaces>((ref) {
  final s = PresenceSurfaces();
  ref.onDispose(s.dispose);
  return s;
});

/// Your partner's presence, while you are both in a couple and sharing is
/// on. [PartnerHere.away] otherwise.
final partnerPresenceProvider = StreamProvider<PartnerHere>((ref) {
  final session = ref.watch(sessionProvider).value;
  final couple = session?.couple?.id;
  final sharing = ref.watch(presenceSharingProvider);
  if (session == null || couple == null || !session.isConnected || !sharing) {
    return Stream.value(PartnerHere.away);
  }
  return ref
      .watch(presenceSourceProvider)
      .watch(
        coupleId: couple,
        userId: session.userId,
        surface: ref.watch(presenceSurfacesProvider),
      )
      .distinct();
});

/// Announces [surface] while [child] is on screen.
class PresenceScope extends ConsumerStatefulWidget {
  const PresenceScope({super.key, required this.surface, required this.child});

  final String surface;
  final Widget child;

  @override
  ConsumerState<PresenceScope> createState() => _PresenceScopeState();
}

class _PresenceScopeState extends ConsumerState<PresenceScope> {
  late final PresenceSurfaces _surfaces;

  @override
  void initState() {
    super.initState();
    _surfaces = ref.read(presenceSurfacesProvider);
    _surfaces.push(this, widget.surface);
  }

  @override
  void didUpdateWidget(PresenceScope old) {
    super.didUpdateWidget(old);
    if (old.surface != widget.surface) _surfaces.push(this, widget.surface);
  }

  @override
  void dispose() {
    _surfaces.pop(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Birlikte açın": when you are both on the same sealed item, one tap opens
/// it on both phones at once. Realtime broadcast; no content is sent.
abstract interface class TogetherReveal {
  /// Fires when your partner opened [surface] for both of you.
  Stream<void> opened(String surface);

  void open(String surface);
}

class BroadcastTogetherReveal implements TogetherReveal {
  BroadcastTogetherReveal(this._channels);

  final BroadcastChannels _channels;

  static String _name(String surface) => 'reveal:$surface';

  @override
  Stream<void> opened(String surface) =>
      _channels.listen(_name(surface), 'open');

  @override
  void open(String surface) => _channels.send(_name(surface), 'open');
}

class NoTogetherReveal implements TogetherReveal {
  const NoTogetherReveal();

  @override
  Stream<void> opened(String surface) => const Stream.empty();

  @override
  void open(String surface) {}
}

final togetherRevealProvider = Provider<TogetherReveal>((ref) {
  try {
    return BroadcastTogetherReveal(ref.watch(broadcastChannelsProvider));
  } on Object {
    return const NoTogetherReveal();
  }
});
