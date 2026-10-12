import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/broadcast_channels.dart';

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

/// Over [BroadcastChannels]: one channel per conversation, shared and
/// counted, so the same conversation open on two stacked screens never
/// subscribes twice.
class SupabaseTypingChannel implements TypingChannel {
  SupabaseTypingChannel(this._channels);

  final BroadcastChannels _channels;

  static String _name(String conversation) => 'typing:$conversation';

  @override
  Stream<bool> partnerTyping(String conversation) {
    Timer? quiet;
    StreamSubscription<void>? sub;
    late final StreamController<bool> out;
    out = StreamController<bool>(
      onListen: () {
        sub = _channels.listen(_name(conversation), 'typing').listen((_) {
          if (out.isClosed) return;
          out.add(true);
          quiet?.cancel();
          quiet = Timer(const Duration(seconds: 5), () {
            if (!out.isClosed) out.add(false);
          });
        });
      },
      onCancel: () async {
        quiet?.cancel();
        await sub?.cancel();
      },
    );
    return out.stream;
  }

  @override
  void ping(String conversation) =>
      _channels.send(_name(conversation), 'typing');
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
    return SupabaseTypingChannel(ref.watch(broadcastChannelsProvider));
  } on Object {
    // A missing client must never break the conversation itself.
    return const NoTypingChannel();
  }
});
