import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../premium/data/entitlement_repository.dart';
import '../../../session/presentation/session_controller.dart';
import '../../data/pack_catalog_repository.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/topic_bond.dart';

/// The theme catalog (`pack_catalog`). Re-read when the couple, its flirty
/// consent or its premium state changes, so a purchase or a mutual opt-in
/// shows at once. Locks are the server's call.
final packCatalogProvider = FutureProvider.autoDispose<PackCatalog>((
  ref,
) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  ref.watch(sessionProvider.select((s) => s.value?.couple?.flirtyEnabled));
  ref.watch(isPremiumProvider);
  return ref.watch(packCatalogRepositoryProvider).fetch();
});

/// Questions of each topic answered together, by pack id (`topic_bonds`):
/// what the bond stages on the topic covers and the suggestion are made of.
final topicBondsProvider = FutureProvider.autoDispose<Map<String, int>>((
  ref,
) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(packCatalogRepositoryProvider).bonds();
});

/// The first six, hand-set (Günlük, Derin, Eğlenceli, Flörtöz, Romantik,
/// İletişim); every other topic follows in the server's order.
List<ThemePack> leadTopicsFirst(List<ThemePack> all) {
  const lead = [
    'gunluk',
    'derin',
    'eglenceli',
    'flortoz',
    'romantik',
    'iletisim',
  ];
  return [
    for (final id in lead) ...all.where((p) => p.id == id),
    ...all.where((p) => !lead.contains(p.id)),
  ];
}

/// Topics with the most stars first (the bond stage, then the questions
/// answered together); topics with the same stars keep their given order.
List<ThemePack> sortedByStars(
  List<ThemePack> packs,
  Map<String, int> together,
) {
  int stage(ThemePack p) => TopicBond(
    together: together[p.id] ?? 0,
    total: p.questionCount,
  ).stage.index;
  final order = {for (final (i, p) in packs.indexed) p.id: i};
  return [...packs]..sort((a, b) {
    final byStage = stage(b).compareTo(stage(a));
    if (byStage != 0) return byStage;
    final byTogether = (together[b.id] ?? 0).compareTo(together[a.id] ?? 0);
    return byTogether != 0 ? byTogether : order[a.id]!.compareTo(order[b.id]!);
  });
}
