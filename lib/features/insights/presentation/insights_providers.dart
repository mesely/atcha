import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/couple_pulse.dart';

import '../../session/presentation/session_controller.dart';
import '../data/insights_repository.dart';
import '../domain/insights_overview.dart';

/// Below this many items answered together, insights wait: "the theme you
/// talk about most" after three questions would be noise.
const insightsMinimumAnswered = 5;

/// Per theme, "where you choose alike" needs at least this many structured
/// items, and the denominator is always shown next to it.
const insightsMinimumSameTotal = 4;

/// `insights_overview()` for the current couple. Shared by the Biz teaser
/// and the insights screen; null without a partner (nothing to describe).
final insightsOverviewProvider = FutureProvider<InsightsOverview?>((ref) async {
  final couple = ref.watch(
    sessionProvider.select(
      (s) => s.value?.isConnected == true ? s.value?.couple?.id : null,
    ),
  );
  if (couple == null) return null;
  ref.watch(pulseProvider(PulseTopic.today));
  ref.watch(pulseProvider(PulseTopic.sessions));
  ref.watch(pulseProvider(PulseTopic.threads));
  return ref.read(insightsRepositoryProvider).fetchOverview();
}, retry: (_, _) => null);
