import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/guides_repository.dart';
import '../domain/guide.dart';

final guideCatalogProvider = FutureProvider<GuideCatalog>((ref) async {
  return ref.watch(guidesRepositoryProvider).fetchCatalog();
});

final guideSessionsProvider = FutureProvider<List<GuideSessionSummary>>((ref) async {
  return ref.watch(guidesRepositoryProvider).listSessions();
});

final guideProvider = FutureProvider.family<Guide, String>((ref, id) async {
  return ref.watch(guidesRepositoryProvider).fetchGuide(id);
});

final guideSessionProvider = FutureProvider.family<GuideSession, String>((ref, id) async {
  return ref.watch(guidesRepositoryProvider).fetchSession(id);
});
