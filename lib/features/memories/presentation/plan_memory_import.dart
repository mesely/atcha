import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../dates/domain/date_idea.dart';
import '../data/memory_repository.dart';
import '../domain/memory.dart';

MemoryDraft memoryFromPlan(
  DateIdea idea,
  DatePlan plan,
  String language,
  DateTime today,
) => MemoryDraft(
  title: idea.title.resolve(language),
  happenedOn: plan.date ?? today,
  locationLabel: plan.venue ?? '',
  category: MemoryCategory.date,
);

/// Current storage checks bind a memory photo to its own memory folder.
/// An authenticated download and normal processed upload is required;
/// retaining a plan path would violate ownership and janitor rules.
final planPhotoImportProvider = Provider<Future<Uint8List> Function(String)>((
  ref,
) {
  final client = ref.watch(supabaseClientProvider);
  return (path) => client.storage
      .from(coupleMediaBucket)
      .download(path)
      .timeout(const Duration(seconds: 20));
});
