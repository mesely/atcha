import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';

/// A content pack as one game family offers it (`play_catalog`). Premium
/// packs a free couple can't open still show, marked [locked]; their
/// questions stay on the server.
@immutable
class PackOption {
  const PackOption({
    required this.id,
    required this.title,
    required this.description,
    required this.tone,
    required this.isPremium,
    required this.locked,
    required this.questionCount,
  });

  factory PackOption.fromJson(Map<String, Object?> json) => PackOption(
    id: json['id']! as String,
    title: LocalizedText.fromJson(json['title']),
    description: LocalizedText.fromJson(json['description']),
    tone: Tone.parse(json['tone']),
    isPremium: json['is_premium'] == true,
    locked: json['locked'] == true,
    questionCount: (json['question_count'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final Tone tone;
  final bool isPremium;
  final bool locked;
  final int questionCount;
}

/// One game family (Beni Ne Kadar Tanıyorsun?, Hangimiz Daha…?, …). Rows in
/// `game_types`: new families need no app release.
@immutable
class GameFamily {
  const GameFamily({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.roundSize,
    required this.packs,
    this.isQuiz = false,
  });

  factory GameFamily.fromJson(Map<String, Object?> json) => GameFamily(
    id: json['id']! as String,
    title: json['id'] == 'predict' && json['mode'] == 'predict'
        ? const LocalizedText({
            'tr': 'Ne Kadar Benziyoruz?',
            'en': 'How Alike Are We?',
            'es': '¿Cuánto nos parecemos?',
            'pt-BR': 'O quanto a gente se parece?',
            'de': 'Wie ähnlich sind wir uns?',
            'fr': 'À quel point se ressemble-t-on ?',
            'uk': 'Наскільки ми схожі?',
          })
        : LocalizedText.fromJson(json['title']),
    subtitle: json['id'] == 'predict' && json['mode'] == 'predict'
        ? const LocalizedText({
            'tr': 'İkiniz de kendiniz için cevaplayın, sonra yan yana görün.',
            'en': 'Answer for yourselves, then see your answers side by side.',
            'es': 'Respondan cada uno por sí mismo y después vean las respuestas juntas.',
            'pt-BR': 'Cada um responde por si e depois vocês veem as respostas lado a lado.',
            'de': 'Beantwortet die Fragen für euch selbst und seht dann eure Antworten nebeneinander.',
            'fr': 'Répondez chacun pour vous, puis voyez vos réponses côte à côte.',
            'uk':
                'Кожен відповідає за себе, а потім ви бачите відповіді поруч.',
          })
        : LocalizedText.fromJson(json['subtitle']),
    mode: switch (CompareMode.parse(json['mode'])) {
      CompareMode.predict => CompareMode.match,
      final mode => mode,
    },
    roundSize: (json['round_size'] as num?)?.toInt() ?? 5,
    // Families from an older server carry no category; the self-answer and
    // who-of-us families are the quizzes.
    isQuiz: switch (json['category']) {
      'quiz' => true,
      'game' => false,
      _ => const {'predict', 'who_more', 'guess'}.contains(json['id']),
    },
    packs: [
      for (final p in (json['packs'] as List?) ?? const [])
        PackOption.fromJson((p as Map).cast<String, Object?>()),
    ],
  );

  final String id;
  final LocalizedText title;
  final LocalizedText subtitle;
  final CompareMode mode;
  final int roundSize;
  final List<PackOption> packs;

  /// The product category: a quiz (questions about yourselves) or a game
  /// (quick picks).
  final bool isQuiz;

  /// Packs this couple can start now.
  List<PackOption> get openPacks => [
    for (final p in packs)
      if (!p.locked) p,
  ];

  /// A family is playable when at least one of its packs is open. Bizim
  /// Quizimiz has no packs: it is built from the couple's own answers.
  bool get playable => id == 'bizim_quiz' || openPacks.isNotEmpty;
}

/// What the Play tab can offer this couple.
@immutable
class PlayCatalog {
  const PlayCatalog({
    required this.isPremium,
    required this.freeGamesPerDay,
    required this.games,
    this.dateIdeasAvailable = 0,
    this.dateIdeasLocked = 0,
  });

  factory PlayCatalog.fromJson(Map<String, Object?> json) {
    final ideas = (json['date_ideas'] as Map?)?.cast<String, Object?>();
    return PlayCatalog(
      isPremium: json['is_premium'] == true,
      freeGamesPerDay: (json['free_games_per_day'] as num?)?.toInt() ?? 2,
      games: [
        for (final g in (json['games'] as List?) ?? const [])
          GameFamily.fromJson((g as Map).cast<String, Object?>()),
      ],
      dateIdeasAvailable: (ideas?['available'] as num?)?.toInt() ?? 0,
      dateIdeasLocked: (ideas?['locked'] as num?)?.toInt() ?? 0,
    );
  }

  static const empty = PlayCatalog(
    isPremium: false,
    freeGamesPerDay: 2,
    games: [],
  );

  final bool isPremium;
  final int freeGamesPerDay;
  final List<GameFamily> games;
  final int dateIdeasAvailable;
  final int dateIdeasLocked;

  GameFamily? game(String id) {
    for (final g in games) {
      if (g.id == id) return g;
    }
    return null;
  }

  /// Families no longer offered (Tahmin Et, 1.0.5): their past rounds stay
  /// in history; they are never shown to start again.
  static const retired = {'guess'};

  List<GameFamily> get quizzes => [
    for (final g in games)
      if (g.isQuiz && !retired.contains(g.id)) g,
  ];

  List<GameFamily> get rounds => [
    for (final g in games)
      if (!g.isQuiz && !retired.contains(g.id)) g,
  ];
}
