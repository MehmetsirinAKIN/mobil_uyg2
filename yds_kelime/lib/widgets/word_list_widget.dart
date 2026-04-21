import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import 'word_card_widget.dart';

class WordListWidget extends StatelessWidget {
  final List<WordEntry> words;
  final String searchTerm;
  final Function(int) onDeleteWord;
  final Function(int) onToggleTranslation;
  final Function(int)? onEditWord;

  const WordListWidget({
    super.key,
    required this.words,
    required this.searchTerm,
    required this.onDeleteWord,
    required this.onToggleTranslation,
    this.onEditWord,
  });

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty && searchTerm.isNotEmpty) {
      return _buildEmptySearchResult(context);
    }

    return ListView.builder(
      itemCount: words.length,
      // Performans için cache extent
      cacheExtent: 500,
      // Lazy loading için
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final entry = words[index];
        // Sadece ilk 3 öğe için animasyon, performans için
        if (index < 3) {
          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 150 + (index * 30)),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 10 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: WordCardWidget(
              entry: entry,
              onDelete: () => onDeleteWord(index),
              onToggleTranslation: () => onToggleTranslation(index),
              onEdit: onEditWord != null ? () => onEditWord!(index) : null,
            ),
          );
        } else {
          // Diğer öğeler için animasyon yok
          return WordCardWidget(
            entry: entry,
            onDelete: () => onDeleteWord(index),
            onToggleTranslation: () => onToggleTranslation(index),
            onEdit: onEditWord != null ? () => onEditWord!(index) : null,
          );
        }
      },
    );
  }

  Widget _buildEmptySearchResult(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Arama sonucu bulunamadı',
            style: TextStyle(
              color: Theme.of(context).textTheme.titleMedium?.color,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"$searchTerm" için sonuç yok',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}