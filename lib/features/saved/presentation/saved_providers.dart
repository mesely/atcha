import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../question/presentation/saved_reveals.dart';
import '../../session/presentation/session_controller.dart';
import '../data/saved_items_repository.dart';
import '../domain/saved_item.dart';

/// Saved reveals per `list_saved_items` page.
const savedPageSize = 30;

@immutable
class SavedItemsState {
  const SavedItemsState({
    this.items = const [],
    this.hasMore = false,
    this.loadingMore = false,
  });

  /// Newest saved first.
  final List<SavedItem> items;

  /// The last page was full: older saves may exist.
  final bool hasMore;
  final bool loadingMore;

  SavedItemsState copyWith({
    List<SavedItem>? items,
    bool? hasMore,
    bool? loadingMore,
  }) => SavedItemsState(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// The couple's saved reveals ("Kaydedilenler"), shared by the Biz teaser
/// and the saved screen. Empty without a couple.
final savedItemsProvider =
    AsyncNotifierProvider<SavedItemsController, SavedItemsState>(
      SavedItemsController.new,
      retry: (_, _) => null,
    );

class SavedItemsController extends AsyncNotifier<SavedItemsState> {
  /// Set while this list re-reads the bookmark set itself, so that echo
  /// doesn't reload the list.
  bool _syncing = false;

  @override
  Future<SavedItemsState> build() async {
    // Wait for the real session before publishing an empty shelf. A
    // temporary empty value during bootstrap would be retained by Riverpod
    // and mask the connected couple's first loading/error state.
    final session = await ref.watch(sessionProvider.future);
    final couple = session?.couple?.id;
    if (couple == null) return const SavedItemsState();
    // A reveal saved or forgotten elsewhere (Today, the answer screen)
    // changes the bookmark set: read the list again.
    ref.listen(savedRevealsProvider, (previous, next) {
      if (!next.hasValue || next.isLoading) return;
      if (_syncing) {
        _syncing = false;
        return;
      }
      final before = previous?.value;
      if (before != null && !setEquals(before, next.value)) {
        ref.invalidateSelf();
      }
    });
    final rows = await ref
        .read(savedItemsRepositoryProvider)
        .list(limit: savedPageSize);
    return SavedItemsState(items: rows, hasMore: rows.length >= savedPageSize);
  }

  /// Loads the next older page; does nothing while one is in flight or at
  /// the end. Rethrows a failure (the list stays as it was).
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final rows = await ref
          .read(savedItemsRepositoryProvider)
          .list(cursor: SavedCursor.after(current.items), limit: savedPageSize);
      if (!ref.mounted) return;
      final known = {for (final s in current.items) s.id};
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          items: [
            ...latest.items,
            for (final r in rows)
              if (!known.contains(r.id)) r,
          ],
          hasMore: rows.length >= savedPageSize,
          loadingMore: false,
        ),
      );
    } on Object catch (e) {
      if (ref.mounted) {
        state = AsyncData(
          (state.value ?? current).copyWith(loadingMore: false),
        );
      }
      throw mapError(e);
    }
  }

  /// Forgets [saved] for both of you. The card leaves at once and comes
  /// back where it was if the server refuses. Returns its old position, for
  /// [restore].
  Future<int> unsave(SavedItem saved) async {
    final current = state.value ?? const SavedItemsState();
    final index = current.items.indexWhere((s) => s.id == saved.id);
    state = AsyncData(
      current.copyWith(
        items: [
          for (final s in current.items)
            if (s.id != saved.id) s,
        ],
      ),
    );
    try {
      await ref
          .read(savedItemsRepositoryProvider)
          .setSaved(saved.itemId, saved: false);
      _syncBookmarks();
      return index;
    } on Object catch (e) {
      if (ref.mounted) _insert(saved, index);
      throw mapError(e);
    }
  }

  /// Undo: saves the item again and puts the card back at [index].
  Future<void> restore(SavedItem saved, int index) async {
    _insert(saved, index);
    try {
      await ref
          .read(savedItemsRepositoryProvider)
          .setSaved(saved.itemId, saved: true);
      _syncBookmarks();
    } on Object catch (e) {
      if (ref.mounted) {
        final current = state.value ?? const SavedItemsState();
        state = AsyncData(
          current.copyWith(
            items: [
              for (final s in current.items)
                if (s.id != saved.id) s,
            ],
          ),
        );
      }
      throw mapError(e);
    }
  }

  void _insert(SavedItem saved, int index) {
    final current = state.value ?? const SavedItemsState();
    if (current.items.any((s) => s.id == saved.id)) return;
    final items = [...current.items];
    items.insert(index.clamp(0, items.length), saved);
    state = AsyncData(current.copyWith(items: items));
  }

  /// Today and the answer screen show a filled bookmark from their own
  /// set; re-read it so they agree with this list.
  void _syncBookmarks() {
    if (!ref.mounted) return;
    _syncing = ref.exists(savedRevealsProvider);
    ref.invalidate(savedRevealsProvider);
  }
}
