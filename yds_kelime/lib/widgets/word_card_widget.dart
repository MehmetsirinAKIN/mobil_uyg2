import 'dart:async';
import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import 'colored_synonyms_display.dart';

class WordCardWidget extends StatefulWidget {
  final WordEntry entry;
  final VoidCallback onDelete;
  final VoidCallback onToggleTranslation;
  final VoidCallback? onEdit;

  const WordCardWidget({
    super.key,
    required this.entry,
    required this.onDelete,
    required this.onToggleTranslation,
    this.onEdit,
  });

  @override
  State<WordCardWidget> createState() => _WordCardWidgetState();
}

class _WordCardWidgetState extends State<WordCardWidget> {
  Timer? _hideTimer;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ColoredSynonymsDisplay(entry: widget.entry)),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.onEdit != null)
                      SizedBox(
                        width: 20,
                        height: 30,
                        child: IconButton(
                          onPressed: widget.onEdit,
                          icon: Icon(Icons.edit, color: Colors.blue.shade600, size: 20),
                          tooltip: 'Kelimeyi düzenle',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: IconButton(
                        onPressed: () => _showDeleteConfirmation(context),
                        icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                        tooltip: 'Kelimeyi sil',
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 1),
            GestureDetector(
              onTap: _handleTranslationToggle,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: widget.entry.isTranslationVisible
                      ? (Theme.of(context).brightness == Brightness.dark 
                          ? Colors.blue.shade800.withOpacity(0.3)
                          : Colors.blue.shade100)
                      : (Theme.of(context).brightness == Brightness.dark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.grey.shade600
                        : Colors.grey,
                  ),
                ),
                child: Text(
                  widget.entry.isTranslationVisible
                      ? widget.entry.turkishTranslation
                      : 'Türkçe çeviriyi görmek için tıklayın',
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: widget.entry.isTranslationVisible
                        ? FontStyle.normal
                        : FontStyle.italic,
                    color: widget.entry.isTranslationVisible
                        ? Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange.shade600),
              const SizedBox(width: 8),
              const Text('Kelimeyi Sil'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bu kelimeyi silmek istediğinizden emin misiniz?'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.grey.shade800
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.grey.shade600
                        : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.englishWord,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                    if (widget.entry.synonyms.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        'Eş anlamlılar: ${widget.entry.synonyms.join(', ')}',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 1),
                    Text(
                      widget.entry.turkishTranslation,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '⚠️ Bu işlem geri alınamaz!',
                style: TextStyle(
                  color: Colors.red.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onDelete();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );
  }

  void _handleTranslationToggle() {
    // Mevcut timer'ı iptal et
    _hideTimer?.cancel();
    
    // Çeviriyi göster
    widget.onToggleTranslation();
    
    // Eğer çeviri görünür hale geldiyse, 3 saniye sonra gizle
    if (widget.entry.isTranslationVisible) {
      _hideTimer = Timer(const Duration(seconds: 3), () {
        if (mounted && widget.entry.isTranslationVisible) {
          widget.onToggleTranslation();
        }
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }
}