import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../saved/data/saved_items_repository.dart';
import '../../session/presentation/session_controller.dart';

/// How many saved reveals are read to know what is already saved. Saving
/// adds to the front of the list, so a recent reveal is always within it.
const savedRevealsWindow = 100;

/// Item ids the couple saved (couple-shared, revealed items only), so
/// Today and the answer screen can show a filled bookmark. Toggling is
/// optimistic and reverts if the server refuses.
final savedRevealsProvider = AsyncNotifierProvider<SavedReveals, Set<String>>(
  SavedReveals.new,
  retry: (_, _) => null,
);

class SavedReveals extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final couple = ref.watch(
      sessionProvider.select((s) => s.value?.couple?.id),
    );
    if (couple == null) return const {};
    try {
      final rows = await ref
          .read(savedItemsRepositoryProvider)
          .list(limit: savedRevealsWindow);
      return {for (final r in rows) r.item.id};
    } on Object {
      // Not knowing only means an empty bookmark; saving still works.
      return const {};
    }
  }

  bool isSaved(String itemId) => state.value?.contains(itemId) ?? false;

  /// Saves (or forgets) [itemId] for both of you. Returns the new state;
  /// rethrows (after reverting) when the server refuses.
  Future<bool> toggle(String itemId, {String? presentation}) async {
    final before = state.value ?? const <String>{};
    final saving = !before.contains(itemId);
    state = AsyncData(
      saving ? {...before, itemId} : ({...before}..remove(itemId)),
    );
    try {
      final now = await ref
          .read(savedItemsRepositoryProvider)
          .setSaved(itemId, saved: saving);
      if (saving && now) {
        unawaited(
          ref
              .read(analyticsProvider)
              .track(
                AnalyticsEvent.itemSaved,
                props: {AnalyticsProp.presentation: ?presentation},
              ),
        );
      }
      return now;
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}
