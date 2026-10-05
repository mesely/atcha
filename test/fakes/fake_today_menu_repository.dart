import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/today/data/today_menu_repository.dart';
import 'package:atcha/features/today/domain/today_menu.dart';

/// In-memory [TodayMenuRepository]: serves [menu] (as the server's JSON),
/// or fails when there is none, the way an older backend would.
class FakeTodayMenuRepository implements TodayMenuRepository {
  FakeTodayMenuRepository({this.menu});

  Map<String, Object?>? menu;
  int fetchCount = 0;
  String? lastTimezone;

  @override
  Future<TodayMenu> fetch({String? timezone}) async {
    fetchCount++;
    lastTimezone = timezone;
    final m = menu;
    if (m == null) throw const UnknownFailure();
    return TodayMenu.fromJson(m);
  }
}

/// `get_today_menu` payloads.
abstract final class MenuFixtures {
  static Map<String, Object?> status({
    bool mine = false,
    bool partner = false,
    bool revealed = false,
  }) => {
    'my_answered': mine,
    'partner_answered': partner,
    'revealed': revealed,
  };

  static Map<String, Object?> pick(
    String family,
    String title,
    String prompt, {
    String pack = 'Gündelik',
    String mode = 'reveal',
    Map<String, Object?>? status,
    bool solo = false,
  }) => {
    'game_type_id': family,
    'title': {'tr': title, 'en': title},
    'subtitle': {'tr': '$title üzerine', 'en': title},
    'mode': mode,
    'activity_id': solo ? null : 'act-$family',
    'pack': solo
        ? null
        : {
            'id': 'pack-$family',
            'title': {'tr': pack},
            'tone': 'light',
            'is_premium': false,
          },
    'item': solo
        ? null
        : {
            'id': 'item-$family',
            'activity_id': 'act-$family',
            'format': 'binary',
            'mode': 'match',
            'allow_prediction': false,
            'prompt': {'tr': prompt},
            'options': [
              {
                'id': 'a',
                'label': {'tr': 'Evet'},
              },
              {
                'id': 'b',
                'label': {'tr': 'Hayır'},
              },
            ],
            'tone': 'light',
            'pack_id': 'pack-$family',
            ...(status ?? MenuFixtures.status()),
          },
  };

  static Map<String, Object?> guide({String? activeSession}) => {
    'id': 'g_yeniden_mesaj',
    'title': {'tr': 'Yeniden mesajlaşmak'},
    'subtitle': {'tr': 'Gün içinde birbirinize küçük notlar.'},
    'category': 'communication',
    'minutes': 10,
    'tone': 'light',
    'art': '',
    'is_premium': false,
    'active_session': activeSession,
  };

  /// A connected couple's day: three families in three different states.
  static Map<String, Object?> connected({bool withGuide = true}) => {
    'day': '2026-10-01',
    'is_premium': false,
    'partner_required': false,
    'games': [
      pick(
        'who_more',
        'Kim Daha',
        'Kim daha çok uyur?',
        status: status(revealed: true, mine: true, partner: true),
      ),
      pick(
        'would_you_rather',
        'Hangisini Seçerdin',
        'Dağ mı deniz mi?',
        pack: 'Tatil',
      ),
      pick(
        'this_or_that',
        'Bu mu O mu',
        'Çay mı kahve mi?',
        pack: 'Sabahlar',
        status: status(partner: true),
      ),
    ],
    'guide': withGuide ? guide() : null,
  };

  static Map<String, Object?> solo() => {
    'day': '2026-10-01',
    'is_premium': false,
    'partner_required': true,
    'games': [
      pick('who_more', 'Kim Daha', '', solo: true),
      pick('this_or_that', 'Bu mu O mu', '', solo: true),
    ],
    'guide': guide(),
  };
}
