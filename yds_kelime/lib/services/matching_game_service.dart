import 'dart:math' as math;
import '../models/word_entry.dart';
import '../models/matching_game.dart';

class MatchingGameService {
  static const int _baseScore = 100;
  static const int _streakBonus = 50;
  static const int _timeBonus = 10;

  List<MatchingCard> generateCards(List<WordEntry> wordEntries, GameDifficulty difficulty) {
    // Rastgele kelimeler seç
    final shuffledWords = List<WordEntry>.from(wordEntries)..shuffle();
    final selectedWords = shuffledWords.take(difficulty.pairs).toList();

    List<MatchingCard> cards = [];

    // Her kelime için İngilizce ve Türkçe kart oluştur
    for (int i = 0; i < selectedWords.length; i++) {
      final word = selectedWords[i];
      
      // İngilizce kart
      cards.add(MatchingCard(
        id: 'en_$i',
        content: word.englishWord,
        type: MatchingCardType.english,
      ));

      // Türkçe kart
      cards.add(MatchingCard(
        id: 'tr_$i',
        content: word.turkishTranslation,
        type: MatchingCardType.turkish,
      ));
    }

    // Kartları karıştır
    cards.shuffle();
    return cards;
  }

  bool areCardsMatching(MatchingCard card1, MatchingCard card2, List<WordEntry> wordEntries) {
    if (card1.type == card2.type) return false;

    // Kartların içeriklerini al
    final englishContent = card1.type == MatchingCardType.english ? card1.content : card2.content;
    final turkishContent = card1.type == MatchingCardType.turkish ? card1.content : card2.content;

    // WordEntry listesinde eşleşme var mı kontrol et
    return wordEntries.any((word) => 
      word.englishWord.toLowerCase() == englishContent.toLowerCase() &&
      word.turkishTranslation.toLowerCase() == turkishContent.toLowerCase()
    );
  }

  int calculateScore(MatchingGameState state, bool isMatch, int timeElapsed) {
    if (!isMatch) return state.score;

    int score = _baseScore;
    
    // Streak bonusu
    score += state.streak * _streakBonus;
    
    // Zaman bonusu (hızlı eşleştirme için)
    if (timeElapsed < 3) {
      score += _timeBonus * (3 - timeElapsed);
    }
    
    // Verimlilik bonusu
    if (state.efficiency > 80) {
      score += 50;
    }

    return state.score + score;
  }

  MatchingGameState processCardSelection(
    MatchingGameState currentState,
    String cardId,
    List<WordEntry> wordEntries,
  ) {
    final cards = List<MatchingCard>.from(currentState.cards);
    final selectedCard = cards.firstWhere((card) => card.id == cardId);
    
    // Kart zaten eşleşmişse veya seçilmişse işlem yapma
    if (selectedCard.isMatched || selectedCard.isSelected) {
      return currentState;
    }

    // Kartı seç
    final cardIndex = cards.indexOf(selectedCard);
    cards[cardIndex] = selectedCard.copyWith(isSelected: true, isFlipped: true);
    
    List<String> newSelectedCardIds = List.from(currentState.selectedCardIds)..add(cardId);

    // İki kart seçildiyse eşleşme kontrolü yap
    if (newSelectedCardIds.length == 2) {
      final card1 = cards.firstWhere((card) => card.id == newSelectedCardIds[0]);
      final card2 = cards.firstWhere((card) => card.id == newSelectedCardIds[1]);
      
      final isMatch = areCardsMatching(card1, card2, wordEntries);
      
      if (isMatch) {
        // Eşleşme var - kartları eşleşmiş olarak işaretle
        final card1Index = cards.indexOf(card1);
        final card2Index = cards.indexOf(card2);
        
        cards[card1Index] = card1.copyWith(isMatched: true, isSelected: false);
        cards[card2Index] = card2.copyWith(isMatched: true, isSelected: false);
        
        final newStreak = currentState.streak + 1;
        final newMaxStreak = math.max(currentState.maxStreak, newStreak);
        final newScore = calculateScore(currentState, true, 0);
        
        return currentState.copyWith(
          cards: cards,
          selectedCardIds: [],
          moves: currentState.moves + 1,
          matches: currentState.matches + 1,
          score: newScore,
          streak: newStreak,
          maxStreak: newMaxStreak,
          isGameCompleted: currentState.matches + 1 == currentState.totalPairs,
        );
      } else {
        // Eşleşme yok - kartları geri çevir (biraz bekledikten sonra)
        return currentState.copyWith(
          cards: cards,
          selectedCardIds: newSelectedCardIds,
          moves: currentState.moves + 1,
          streak: 0, // Streak sıfırla
        );
      }
    }

    return currentState.copyWith(
      cards: cards,
      selectedCardIds: newSelectedCardIds,
    );
  }

  MatchingGameState flipBackUnmatchedCards(MatchingGameState currentState) {
    final cards = currentState.cards.map((card) {
      if (card.isSelected && !card.isMatched) {
        return card.copyWith(isSelected: false, isFlipped: false);
      }
      return card;
    }).toList();

    return currentState.copyWith(
      cards: cards,
      selectedCardIds: [],
    );
  }

  List<WordEntry> getRequiredWords(List<WordEntry> allWords, GameDifficulty difficulty) {
    if (allWords.length < difficulty.pairs) {
      return allWords;
    }
    return allWords.take(difficulty.pairs).toList();
  }
}