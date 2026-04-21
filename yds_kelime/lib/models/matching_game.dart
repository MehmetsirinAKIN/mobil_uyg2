class MatchingCard {
  final String id;
  final String content;
  final MatchingCardType type;
  bool isFlipped;
  bool isMatched;
  bool isSelected;

  MatchingCard({
    required this.id,
    required this.content,
    required this.type,
    this.isFlipped = false,
    this.isMatched = false,
    this.isSelected = false,
  });

  MatchingCard copyWith({
    bool? isFlipped,
    bool? isMatched,
    bool? isSelected,
  }) {
    return MatchingCard(
      id: id,
      content: content,
      type: type,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

enum MatchingCardType {
  english,
  turkish,
}

class MatchingGameState {
  final List<MatchingCard> cards;
  final int score;
  final int moves;
  final int matches;
  final int timeElapsed;
  final bool isGameCompleted;
  final List<String> selectedCardIds;
  final int streak;
  final int maxStreak;

  const MatchingGameState({
    required this.cards,
    this.score = 0,
    this.moves = 0,
    this.matches = 0,
    this.timeElapsed = 0,
    this.isGameCompleted = false,
    this.selectedCardIds = const [],
    this.streak = 0,
    this.maxStreak = 0,
  });

  MatchingGameState copyWith({
    List<MatchingCard>? cards,
    int? score,
    int? moves,
    int? matches,
    int? timeElapsed,
    bool? isGameCompleted,
    List<String>? selectedCardIds,
    int? streak,
    int? maxStreak,
  }) {
    return MatchingGameState(
      cards: cards ?? this.cards,
      score: score ?? this.score,
      moves: moves ?? this.moves,
      matches: matches ?? this.matches,
      timeElapsed: timeElapsed ?? this.timeElapsed,
      isGameCompleted: isGameCompleted ?? this.isGameCompleted,
      selectedCardIds: selectedCardIds ?? this.selectedCardIds,
      streak: streak ?? this.streak,
      maxStreak: maxStreak ?? this.maxStreak,
    );
  }

  int get totalPairs => cards.length ~/ 2;
  double get completionPercentage => matches / totalPairs;
  int get efficiency => moves > 0 ? ((matches * 100) ~/ moves) : 0;
}

enum GameDifficulty {
  easy(pairs: 8, timeBonus: 100),
  medium(pairs: 12, timeBonus: 150),
  hard(pairs: 16, timeBonus: 200);

  const GameDifficulty({
    required this.pairs,
    required this.timeBonus,
  });

  final int pairs;
  final int timeBonus;

  String get displayName {
    switch (this) {
      case GameDifficulty.easy:
        return 'Kolay ';
      case GameDifficulty.medium:
        return 'Orta ';
      case GameDifficulty.hard:
        return 'Zor ';
    }
  }
}