import 'package:atcha/features/weekly_game/weekly_game_data.dart';

const weeklyFilms = [
  'Kazablanka',
  'Roma Tatili',
  'İlk Aşk, İlk Dans',
  'Pretty Woman',
  'Titanik',
  'Aşk Engel Tanımaz',
  'Kırmızı Değirmen',
  'Not Defteri',
  'Aşk ve Gurur',
  'Aşıklar Şehri',
];

String weeklyItemId(int i) => 'i${i.toString().padLeft(2, '0')}';

Map<String, Object?> weeklyList(WeeklyKind kind) => {
  'id': kind == WeeklyKind.ranking ? 'romantic_films' : 'dream_trip',
  'title': {
    'tr': kind == WeeklyKind.ranking
        ? 'Aşk filmleri: hangisi ne zaman çıktı?'
        : 'Hayalinizdeki 5 duraklı gezi',
  },
  'subtitle': {
    'tr': kind == WeeklyKind.ranking
        ? 'Çıkış yılına göre, en eskiden en yeniye sıralayın.'
        : 'Beş durağı ve bütçeyi seçin.',
  },
  'source': {
    'name': 'Wikidata',
    'url': 'https://www.wikidata.org',
    'license': 'CC0 1.0',
  },
  'budget': kind == WeeklyKind.auction ? 100 : null,
  'items': [
    for (var i = 1; i <= 10; i++)
      {
        'id': weeklyItemId(i),
        'label': {
          'tr': kind == WeeklyKind.ranking ? weeklyFilms[i - 1] : 'Durak $i',
        },
        if (kind == WeeklyKind.auction) 'price': 10 + (i % 5) * 5,
      },
  ],
};

/// One side of a two-phone weekly game; the partner's answer is set from the
/// outside, the result appears once both have answered. The ranking week is
/// sent as the server sends it (`predict`).
class FakeWeekly implements WeeklyGameRepository {
  FakeWeekly(this.kind);

  final WeeklyKind kind;
  List<String>? mine;
  List<String>? partner;
  String? myVote;
  String? partnerVote;
  final submitted = <(WeeklyKind, List<String>)>[];

  Map<String, Object?> json() {
    final both = mine != null && partner != null;
    final ids = [for (var i = 1; i <= 10; i++) weeklyItemId(i)];
    final ranking = kind == WeeklyKind.ranking;
    return {
      'week': '2026-10-19',
      'kind': ranking ? 'predict' : kind.name,
      'list': weeklyList(kind),
      'my_answer': mine == null ? null : {(ranking ? 'order' : 'pick'): mine},
      'partner_answered': partner != null,
      'revealed': both,
      'my_vote': myVote,
      'partner_voted': partnerVote != null,
      'finished': both && (ranking || (myVote != null && partnerVote != null)),
      'result': !both
          ? null
          : ranking
          ? {
              'truth': ids,
              'scores': {
                'u-selman': {'score': 84, 'exact': 3},
                'u-hilal': {'score': 62, 'exact': 1},
              },
              'answers': {
                'u-selman': {'order': mine},
                'u-hilal': {'order': partner},
              },
              'facts': {
                'i01': {'n': 1942, 'u': 'year'},
                'i02': {'n': 1953, 'u': 'year'},
              },
            }
          : {
              'rosters': {
                'u-selman': {'pick': mine},
                'u-hilal': {'pick': partner},
              },
              'totals': {'u-selman': 95, 'u-hilal': 100},
              'votes_in':
                  (myVote != null ? 1 : 0) + (partnerVote != null ? 1 : 0),
              'all_voted': myVote != null && partnerVote != null,
              'winner': myVote != null && myVote == partnerVote ? myVote : null,
            },
    };
  }

  @override
  Future<WeeklyGame> current() async => WeeklyGame.fromJson(json());

  @override
  Future<WeeklyGame> submit(WeeklyKind kind, List<String> ids) async {
    submitted.add((kind, ids));
    mine = ids;
    return current();
  }

  @override
  Future<WeeklyGame> vote(String userId) async {
    myVote = userId;
    return current();
  }
}
