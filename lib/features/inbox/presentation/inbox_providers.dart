import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/couple_pulse.dart';
import '../../session/presentation/session_controller.dart';
import '../data/inbox_repository.dart';
import '../domain/inbox_entry.dart';

/// The bell's badge. Refetched on every inbox pulse (a partner event or the
/// other device marking the inbox seen).
final inboxUnreadProvider = FutureProvider.autoDispose<int>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  if (couple == null) return 0;
  ref.watch(pulseProvider(PulseTopic.inbox));
  ref.watch(pulseProvider(PulseTopic.today));
  ref.watch(pulseProvider(PulseTopic.sessions));
  ref.watch(pulseProvider(PulseTopic.threads));
  ref.watch(pulseProvider(PulseTopic.memories));
  return ref.watch(inboxRepositoryProvider).unreadCount();
});

/// The first page of the inbox, live while the screen is open.
final inboxProvider = FutureProvider.autoDispose<List<InboxEntry>>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  if (couple == null) return const [];
  ref.watch(pulseProvider(PulseTopic.inbox));
  ref.watch(pulseProvider(PulseTopic.today));
  ref.watch(pulseProvider(PulseTopic.sessions));
  ref.watch(pulseProvider(PulseTopic.threads));
  ref.watch(pulseProvider(PulseTopic.memories));
  return ref.watch(inboxRepositoryProvider).list();
});
