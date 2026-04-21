import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/word_entry.dart';
import 'colored_synonyms_display.dart';

class ExistingWordWidget extends StatelessWidget {
  final WordEntry entry;
  final List<WordEntry> wordEntries;
  final String? matchedSynonym;

  const ExistingWordWidget({
    super.key,
    required this.entry,
    required this.wordEntries,
    this.matchedSynonym,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightOrange,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade300, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          ColoredSynonymsDisplay(entry: entry),
          const SizedBox(height: 12),
          _buildTranslationSection(context),
          const SizedBox(height: 8),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(Icons.warning_amber, color: Colors.orange.shade600, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            matchedSynonym != null 
                ? 'Eş anlamlı "$matchedSynonym" zaten mevcut:'
                : 'Bu kelime zaten mevcut:',
            style: TextStyle(
              color: AppColors.darkOrange,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTranslationSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: entry.isTranslationVisible 
            ? (Theme.of(context).brightness == Brightness.dark 
                ? Colors.blue.shade800.withOpacity(0.3)
                : Colors.blue.shade100)
            : (Theme.of(context).brightness == Brightness.dark 
                ? Colors.grey.shade700
                : Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.grey.shade600
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              entry.isTranslationVisible
                  ? entry.turkishTranslation
                  : 'Türkçe çeviriyi görmek için tıklayın',
              style: TextStyle(
                fontSize: 14,
                fontStyle: entry.isTranslationVisible
                    ? FontStyle.normal
                    : FontStyle.italic,
                color: entry.isTranslationVisible
                    ? Theme.of(context).textTheme.bodyLarge?.color
                    : Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ),
          IconButton(
            onPressed: () => entry.toggleTranslation(),
            icon: Icon(
              entry.isTranslationVisible 
                  ? Icons.visibility_off 
                  : Icons.visibility,
              color: Colors.grey.shade600,
              size: 20,
            ),
            tooltip: entry.isTranslationVisible 
                ? 'Çeviriyi gizle' 
                : 'Çeviriyi göster',
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          onPressed: () => _moveToTop(context),
          icon: Icon(Icons.arrow_upward, size: 16, color: Colors.blue.shade600),
          label: Text(
            'En Üste Taşı',
            style: TextStyle(color: Colors.blue.shade600, fontSize: 12),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
          ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: () => _deleteWord(context),
          icon: Icon(Icons.delete, size: 16, color: Colors.red.shade600),
          label: Text(
            'Sil',
            style: TextStyle(color: Colors.red.shade600, fontSize: 12),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
          ),
        ),
      ],
    );
  }

  void _moveToTop(BuildContext context) {
    int index = wordEntries.indexOf(entry);
    if (index != -1) {
      wordEntries.removeAt(index);
      entry.isTranslationVisible = true;
      wordEntries.insert(0, entry);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kelime en üste taşındı: "${entry.englishWord}"'),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _deleteWord(BuildContext context) {
    int index = wordEntries.indexOf(entry);
    if (index != -1) {
      wordEntries.removeAt(index);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kelime silindi!'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}