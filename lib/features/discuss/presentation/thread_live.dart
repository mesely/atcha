import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/typing_channel.dart';
import 'thread_actions.dart';

/// How often an open conversation asks for new messages when the live pulse
/// has not already said so (a fallback, not the mechanism). One interval for
/// the thread screen and for the conversation under a result.
const discussionPollInterval = Duration(seconds: 20);

/// What every open conversation does while it is on screen, the same on the
/// thread screen and under a result: a quiet re-read now and then (and on
/// returning to the app), and "Yazıyor…" in both directions.
///
/// The host says which conversation it is ([liveThreadId]) and what to re-read
/// ([liveRefresh]); this keeps the timers, the app lifecycle and the typing
/// channel so the two surfaces cannot drift apart.
mixin ThreadLive<T extends ConsumerStatefulWidget> on ThreadActions<T> {
  String get liveThreadId;

  /// Re-reads the conversation (never throws).
  Future<void> liveRefresh();

  /// Polling and typing are off for a read-only record.
  bool get liveEnabled => true;

  Timer? _livePoll;
  late final AppLifecycleListener _liveLifecycle;
  StreamSubscription<bool>? _typingSub;
  bool _appResumed = true;
  DateTime _lastPing = DateTime.fromMillisecondsSinceEpoch(0);

  /// Your partner is typing in this conversation right now.
  bool partnerTyping = false;

  @override
  void initState() {
    super.initState();
    _liveLifecycle = AppLifecycleListener(
      onResume: () {
        _appResumed = true;
        unawaited(liveRefresh());
      },
      onHide: () => _appResumed = false,
    );
    if (!liveEnabled) return;
    _livePoll = Timer.periodic(discussionPollInterval, (_) {
      final visible =
          mounted &&
          TickerMode.valuesOf(context).enabled &&
          (ModalRoute.of(context)?.isCurrent ?? true);
      if (_appResumed && visible) unawaited(liveRefresh());
    });
    _typingSub = ref
        .read(typingChannelProvider)
        .partnerTyping(liveThreadId)
        .listen((typing) {
          if (mounted && typing != partnerTyping) {
            setState(() => partnerTyping = typing);
          }
        });
  }

  /// Tells your partner you are typing (the composer calls this as the text
  /// changes): at most one signal every two seconds, only with text.
  void pingTyping() {
    if (!liveEnabled || threadInput.text.trim().isEmpty) return;
    final now = DateTime.now();
    if (now.difference(_lastPing) < const Duration(seconds: 2)) return;
    _lastPing = now;
    ref.read(typingChannelProvider).ping(liveThreadId);
  }

  @override
  void dispose() {
    _livePoll?.cancel();
    unawaited(_typingSub?.cancel());
    _liveLifecycle.dispose();
    super.dispose();
  }
}
