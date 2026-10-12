import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_providers.dart';

/// Short-lived Realtime broadcast between the couple's two phones ("typing",
/// "the duel changed"): nothing is stored and no content is sent.
///
/// One channel per name, however many listeners: a screen reopened on top
/// of itself shares the open channel instead of stacking a second one, and
/// a screen closing after another opened cannot remove the channel the new
/// one is using (listeners are counted; the last one out removes it).
class BroadcastChannels {
  BroadcastChannels(this._client);

  final SupabaseClient _client;
  final _open = <String, _Shared>{};

  String? get _me => _client.auth.currentUser?.id;

  /// Every [event] the *other* phone sends on [name]. With [onSubscribed],
  /// the stream also emits when the channel (re)connects, so a listener
  /// can catch up on anything missed while it was away.
  Stream<void> listen(String name, String event, {bool onSubscribed = false}) {
    late final StreamController<void> out;
    out = StreamController<void>(
      onListen: () =>
          (_open[name] ??= _Shared(this, name)).add(out, event, onSubscribed),
      onCancel: () => _open[name]?.remove(out),
    );
    return out.stream;
  }

  /// Sends [event] on [name] if it is open (someone on this phone listens).
  void send(String name, String event) {
    final shared = _open[name];
    if (shared == null) return;
    unawaited(
      shared.channel.sendBroadcastMessage(event: event, payload: {'user': _me}),
    );
  }

  /// Channels open right now (tests and diagnostics).
  @visibleForTesting
  int get openChannels => _open.length;
}

class _Shared {
  _Shared(this._owner, this.name) {
    channel = _owner._client.channel(name);
  }

  final BroadcastChannels _owner;
  final String name;
  late final RealtimeChannel channel;
  final _listeners =
      <StreamController<void>, ({String event, bool onSubscribed})>{};
  final _events = <String>{};
  bool _subscribed = false;

  void add(StreamController<void> out, String event, bool onSubscribed) {
    _listeners[out] = (event: event, onSubscribed: onSubscribed);
    // One callback per event name (broadcast bindings may be added before
    // or after the channel joined).
    if (_events.add(event)) {
      channel.onBroadcast(
        event: event,
        callback: (payload) {
          if (payload['user'] == _owner._me) return;
          _emit((l) => l.event == event);
        },
      );
    }
    if (!_subscribed) {
      _subscribed = true;
      channel.subscribe((status, _) {
        if (status == RealtimeSubscribeStatus.subscribed) {
          _emit((l) => l.onSubscribed);
        }
      });
    }
  }

  Future<void> remove(StreamController<void> out) async {
    _listeners.remove(out);
    if (_listeners.isNotEmpty) return;
    _owner._open.remove(name);
    await _owner._client.removeChannel(channel);
  }

  void _emit(bool Function(({String event, bool onSubscribed})) wants) {
    for (final MapEntry(key: out, value: l) in _listeners.entries.toList()) {
      if (wants(l) && !out.isClosed) out.add(null);
    }
  }
}

/// One per Supabase client: the app's broadcast channels live as long as
/// the client (typing and the duel share it). Throws without a client;
/// callers fall back to their silent versions.
final broadcastChannelsProvider = Provider<BroadcastChannels>(
  (ref) => BroadcastChannels(ref.watch(supabaseClientProvider)),
);
