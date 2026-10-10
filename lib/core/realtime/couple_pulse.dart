import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/session/presentation/session_controller.dart';
import '../supabase/supabase_providers.dart';

/// What changed for the couple (`couple_pulse.topic`, migration
/// 20261010000100). A topic carries no content; it only says which data to
/// read again.
enum PulseTopic {
  /// Today's question or a daily round (answers, reveals).
  today,

  /// Optional rounds, guides and asked questions (Keşfet, sessions).
  sessions,

  /// Saved date plans.
  plans,

  /// Atcha+ access (a purchase, the preview).
  access,

  /// Anılar.
  memories,

  /// The notification inbox and the bell's badge.
  inbox,

  /// Open conversations: messages and reactions (activity and memory threads).
  threads;

  static PulseTopic? parse(Object? v) {
    for (final t in values) {
      if (t.name == v) return t;
    }
    return null;
  }
}

/// Where pulses come from. The app listens to Supabase Realtime; tests and
/// builds without a client use [SilentPulseSource].
abstract interface class PulseSource {
  /// Topics as they change for [coupleId]. After a dropped connection the
  /// stream emits every topic once, so nothing missed stays stale.
  Stream<PulseTopic> watch(String coupleId);
}

class SilentPulseSource implements PulseSource {
  const SilentPulseSource();

  @override
  Stream<PulseTopic> watch(String coupleId) => const Stream.empty();
}

/// One `postgres_changes` channel on `couple_pulse`, filtered to the couple.
/// Realtime applies the table's RLS for the signed-in user, so a couple
/// only ever hears its own rows.
class SupabasePulseSource implements PulseSource {
  SupabasePulseSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<PulseTopic> watch(String coupleId) {
    RealtimeChannel? channel;
    var subscribedOnce = false;
    late final StreamController<PulseTopic> out;
    out = StreamController<PulseTopic>(
      onListen: () {
        channel = _client
            .channel('pulse:$coupleId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'couple_pulse',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'couple_id',
                value: coupleId,
              ),
              callback: (payload) {
                // Your own change is already on your screen.
                final actor = payload.newRecord['actor_id'];
                if (actor != null &&
                    actor == _client.auth.currentUser?.id &&
                    payload.newRecord['topic'] != 'inbox') {
                  return;
                }
                final topic = PulseTopic.parse(payload.newRecord['topic']);
                if (topic != null && !out.isClosed) out.add(topic);
              },
            )
            .subscribe((status, _) {
              if (status != RealtimeSubscribeStatus.subscribed) return;
              // A re-subscription follows a dropped connection: catch up.
              if (subscribedOnce) {
                for (final t in PulseTopic.values) {
                  if (!out.isClosed) out.add(t);
                }
              }
              subscribedOnce = true;
            });
      },
      onCancel: () async {
        final c = channel;
        channel = null;
        if (c != null) await _client.removeChannel(c);
      },
    );
    return out.stream;
  }
}

final pulseSourceProvider = Provider<PulseSource>((ref) {
  try {
    return SupabasePulseSource(ref.watch(supabaseClientProvider));
  } on Object {
    // No initialized client (widget tests, previews): nothing to hear.
    return const SilentPulseSource();
  }
});

/// A counter per topic, bumped by every pulse.
class PulseVersions extends Notifier<Map<PulseTopic, int>> {
  @override
  Map<PulseTopic, int> build() => const {};

  void bump(PulseTopic topic) =>
      state = {...state, topic: (state[topic] ?? 0) + 1};
}

final pulseVersionsProvider =
    NotifierProvider<PulseVersions, Map<PulseTopic, int>>(PulseVersions.new);

/// Watch this in a provider to refetch when [PulseTopic] changes for the
/// couple: `ref.watch(pulseProvider(PulseTopic.plans));`.
final pulseProvider = Provider.family<int, PulseTopic>(
  (ref, topic) => ref.watch(pulseVersionsProvider.select((m) => m[topic] ?? 0)),
);

/// Keeps the couple's channel open while someone is signed in to a couple.
/// The app shell watches it; nothing else needs to.
final pulseListenerProvider = Provider<void>((ref) {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  if (couple == null) return;
  final versions = ref.read(pulseVersionsProvider.notifier);
  final sub = ref
      .watch(pulseSourceProvider)
      .watch(couple)
      .listen(versions.bump);
  ref.onDispose(sub.cancel);
});
