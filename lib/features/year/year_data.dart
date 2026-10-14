import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../question/domain/activity_item.dart' show LocalizedText;
import '../session/presentation/session_controller.dart';

/// "Bizim yılımız": counts and days only (never answer text). Visible from
/// 20 December to 15 January; [preview] marks the hidden preview of the
/// current year outside that window.
@immutable
class YearInReview {
  const YearInReview({
    required this.visible,
    this.preview = false,
    this.year = 0,
    this.daysTogether = 0,
    this.daysThisYear = 0,
    this.answers = 0,
    this.answersMine = 0,
    this.rounds = 0,
    this.topGames = const [],
    this.weeklyGames = 0,
    this.memories = 0,
    this.photos = 0,
    this.activeDays = 0,
    this.bestStreak = 0,
    this.busiestWeekday,
    this.busiestMonth,
  });

  factory YearInReview.fromJson(Map<String, Object?> json) {
    int n(String k) => (json[k] as num?)?.toInt() ?? 0;
    if (json['visible'] != true) return const YearInReview(visible: false);
    return YearInReview(
      visible: true,
      preview: json['preview'] == true,
      year: n('year'),
      daysTogether: n('days_together'),
      daysThisYear: n('days_this_year'),
      answers: n('answers'),
      answersMine: n('answers_mine'),
      rounds: n('rounds'),
      topGames: [
        for (final g in (json['top_games'] as List?) ?? const [])
          (
            LocalizedText.fromJson((g as Map)['title']),
            (g['n'] as num).toInt(),
          ),
      ],
      weeklyGames: n('weekly_games'),
      memories: n('memories'),
      photos: n('photos'),
      activeDays: n('active_days'),
      bestStreak: n('best_streak'),
      busiestWeekday: (json['busiest_weekday'] as num?)?.toInt(),
      busiestMonth: (json['busiest_month'] as num?)?.toInt(),
    );
  }

  final bool visible;
  final bool preview;
  final int year;
  final int daysTogether;
  final int daysThisYear;
  final int answers;
  final int answersMine;
  final int rounds;

  /// The most played game families: their names and counts.
  final List<(LocalizedText, int)> topGames;
  final int weeklyGames;
  final int memories;
  final int photos;
  final int activeDays;
  final int bestStreak;

  /// ISO weekday 1–7 and month 1–12 of most activity.
  final int? busiestWeekday;
  final int? busiestMonth;
}

abstract interface class YearRepository {
  Future<YearInReview> load({bool preview = false});
}

class SupabaseYearRepository implements YearRepository {
  SupabaseYearRepository(this._ref);

  final Ref _ref;

  @override
  Future<YearInReview> load({bool preview = false}) async {
    try {
      final json = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>('year_in_review', params: {'p_preview': preview})
          .timeout(const Duration(seconds: 20));
      return YearInReview.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }
}

final yearRepositoryProvider = Provider<YearRepository>(
  SupabaseYearRepository.new,
);

/// Whether the season card shows on Biz, and what it says.
final yearInReviewProvider = FutureProvider.autoDispose
    .family<YearInReview?, bool>((ref, preview) async {
      final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
      if (couple?.isConnected != true) return null;
      return ref.read(yearRepositoryProvider).load(preview: preview);
    }, retry: (_, _) => null);
