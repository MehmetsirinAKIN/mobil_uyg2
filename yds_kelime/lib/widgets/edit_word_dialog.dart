import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../constants/app_colors.dart';
import '../utils/text_formatter.dart';

class EditWordDialog extends StatefulWidget {
  final WordEntry entry;
  final Function(String word, List<String> synonyms, String translation) onSave;

  const EditWordDialog({
    super.key,
    required this.entry,
    required this.onSave,
  });

  @override
  State<EditWordDialog> createState() => _EditWordDialogState();
}

class _EditWordDialogState extends State<EditWordDialog> {
  late TextEditingController _wordController;
  late TextEditingController _synonymsController;
  late TextEditingController _translationController;

  @override
  void initState() {
    super.initState();
    _wordController = TextEditingController(text: widget.entry.englishWord);
    _synonymsController = TextEditingController(text: widget.entry.synonyms.join(', '));
    _translationController = TextEditingController(text: widget.entry.turkishTranslation);
    
    _synonymsController.addListener(_onSynonymsChanged);
  }

  void _onSynonymsChanged() {
    String text = _synonymsController.text;
    String newText = TextFormatter.formatSynonyms(text);
    
    if (newText != text) {
      int cursorPosition = _synonymsController.selection.baseOffset;
      _synonymsController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: cursorPosition + (newText.length - text.length),
        ),
      );
    }
  }

  void _handleSave() {
    if (_wordController.text.isNotEmpty && 
        _synonymsController.text.isNotEmpty && 
        _translationController.text.isNotEmpty) {
      
      final synonyms = TextFormatter.parseSynonyms(_synonymsController.text);
      
      widget.onSave(
        _wordController.text.trim(),
        synonyms,
        _translationController.text.trim(),
      );

      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen tüm alanları doldurun!'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.edit, color: Colors.blue.shade600),
          const SizedBox(width: 8),
          Text(
            'Kelimeyi Düzenle',
            style: TextStyle(
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // İngilizce kelime
            TextField(
              controller: _wordController,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                labelText: 'İngilizce Kelime',
                labelStyle: TextStyle(color: AppColors.darkGrey),
                prefixIcon: Icon(Icons.language, color: Colors.blue.shade600),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.lightGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade800
                    : Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Eş anlamlılar
            TextField(
              controller: _synonymsController,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                labelText: 'Eş Anlamlılar',
                labelStyle: TextStyle(color: AppColors.darkGrey),
                hintText: 'Enter tuşu ile ayırın',
                hintStyle: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color, 
                  fontSize: 12,
                ),
                prefixIcon: Icon(Icons.format_list_bulleted, color: Colors.green.shade600),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.lightGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.green.shade600, width: 2),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade800
                    : Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Türkçe çeviri
            TextField(
              controller: _translationController,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                labelText: 'Türkçe Çeviri',
                labelStyle: TextStyle(color: AppColors.darkGrey),
                prefixIcon: Icon(Icons.translate, color: Colors.orange.shade600),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.lightGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.orange.shade600, width: 2),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade800
                    : Colors.white,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
          ),
          child: const Text('Kaydet'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _synonymsController.removeListener(_onSynonymsChanged);
    _wordController.dispose();
    _synonymsController.dispose();
    _translationController.dispose();
    super.dispose();
  }
}