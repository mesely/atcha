import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';

/// "Yazıyor…": a short-lived signal between the two of you in one
/// conversation. Realtime broadcast only: nothing is stored, and no message
/// text is ever sent before you send it.
abstract interface class TypingChannel {
  /// True while the partner is typing in [conversation]; false after a few
  /// quiet seconds.
  Stream<bool> partnerTyping(String conversation);

  /// Tell the partner you are typing (callers throttle).
  void ping(String conversation);
}

class SupabaseTypingChannel implements TypingChannel {
  SupabaseTypingChannel(this._client);

  final SupabaseClient _client;
  final _channels = <String, RealtimeChannel>{};

  RealtimeChannel _channel(String conversation) => _channels.putIfAbsent(
    conversation,
    () => _client.channel(
      'typing:$conversation',
    ),
  );

  @override
  Stream<bool> partnerTyping(String conversation) {
    late final StreamController<bool> out;
    Timer? quiet;
    out = StreamController<bool>(
      onListen: () {
        final me = _client.auth.currentUser?.id;
        _channel(conversation)
            .onBroadcast(
              event: 'typing',
              callback: (payload) {
                if (payload['user'] == me || out.isClosed) return;
                out.add(true);
                quiet?.cancel();
                quiet = Timer(const Duration(seconds: 5), () {
                  if (!out.isClosed) out.add(false);
                });
              },
            )
            .subscribe();
      },
      onCancel: () async {
        quiet?.cancel();
        final channel = _channels.remove(conversation);
        if (channel != null) await _client.removeChannel(channel);
      },
    );
    return out.stream;
  }

  @override
  void ping(String conversation) {
    final channel = _channels[conversation];
    if (channel == null) return;
    unawaited(
      channel.sendBroadcastMessage(
        event: 'typing',
        payload: {'user': _client.auth.currentUser?.id},
      ),
    );
  }
}

/// Nothing to send or hear (no backend, tests).
class NoTypingChannel implements TypingChannel {
  const NoTypingChannel();

  @override
  Stream<bool> partnerTyping(String conversation) => const Stream.empty();

  @override
  void ping(String conversation) {}
}

final typingChannelProvider = Provider<TypingChannel>((ref) {
  try {
    return SupabaseTypingChannel(ref.watch(supabaseClientProvider));
  } on Object {
    // A missing client must never break the conversation itself.
    return const NoTypingChannel();
  }
});
