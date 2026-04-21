import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/word_entry.dart';
import '../utils/text_formatter.dart';
import 'colored_text_field.dart';
import 'existing_word_widget.dart';

class WordInputForm extends StatefulWidget {
  final Function(String word, List<String> synonyms, String translation) onAddWord;
  final List<WordEntry> wordEntries;
  final Function(String) findExistingWord;
  final List<WordEntry> Function() getRelatedWords;
  final List<WordEntry> Function(String) findExistingWordsFromSynonyms;
  final String? Function(WordEntry, String) findMatchedSynonym;

  const WordInputForm({
    super.key,
    required this.onAddWord,
    required this.wordEntries,
    required this.findExistingWord,
    required this.getRelatedWords,
    required this.findExistingWordsFromSynonyms,
    required this.findMatchedSynonym,
  });

  @override
  State<WordInputForm> createState() => _WordInputFormState();
}

class _WordInputFormState extends State<WordInputForm> {
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _synonymsController = TextEditingController();
  final TextEditingController _translationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _wordController.addListener(_onWordChanged);
    _synonymsController.addListener(_onSynonymsChanged);
  }

  void _onWordChanged() {
    setState(() {});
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
    setState(() {});
  }

  bool _isWordAlreadyExists() {
    return widget.wordEntries.any((entry) => entry.isEqual(_wordController.text));
  }

  void _handleAddWord() {
    if (_wordController.text.isNotEmpty && 
        _synonymsController.text.isNotEmpty && 
        _translationController.text.isNotEmpty) {
      
      final synonyms = TextFormatter.parseSynonyms(_synonymsController.text);
      
      widget.onAddWord(
        _wordController.text.trim(),
        synonyms,
        _translationController.text.trim(),
      );

      _clearFields();
    }
  }

  void _clearFields() {
    _wordController.clear();
    _synonymsController.clear();
    _translationController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: Theme.of(context).brightness == Brightness.dark 
              ? [const Color(0xFF2B2930), const Color(0xFF1C1B1F)]
              : [AppColors.lightBlue, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            _buildWordField(),
            _buildExistingWordWidget(),
            const SizedBox(height: 8),
            _buildSynonymsField(),
            _buildExistingWordsFromSynonyms(),
            _buildRelatedWordsInfo(),
            const SizedBox(height: 8),
            _buildTranslationField(),
            const SizedBox(height: 12),
            _buildAddButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.add_circle_outline,
          color: Colors.blue.shade600,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          'Yeni Kelime Ekle',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.white
                : AppColors.darkBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildWordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            prefixIcon: Icon(
              Icons.language, 
              color: _isWordAlreadyExists() 
                  ? AppColors.warningOrange 
                  : Colors.blue.shade600
            ),
            suffixIcon: _isWordAlreadyExists()
                ? const Icon(Icons.warning, color: AppColors.warningOrange)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _isWordAlreadyExists() 
                    ? AppColors.warningOrange 
                    : AppColors.lightGrey
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _isWordAlreadyExists() 
                    ? AppColors.warningOrange 
                    : Colors.blue.shade600, 
                width: 2
              ),
            ),
            filled: true,
            fillColor: _isWordAlreadyExists() 
                ? (Theme.of(context).brightness == Brightness.dark 
                    ? Colors.orange.shade900.withOpacity(0.3)
                    : AppColors.lightOrange)
                : (Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade800
                    : Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildExistingWordWidget() {
    if (!_isWordAlreadyExists() || _wordController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final existingWord = widget.findExistingWord(_wordController.text);
    if (existingWord == null) return const SizedBox.shrink();

    return ExistingWordWidget(
      entry: existingWord,
      wordEntries: widget.wordEntries,
    );
  }

  Widget _buildSynonymsField() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ColoredTextField(
        controller: _synonymsController,
        labelText: 'Eş Anlamlılar',
        hintText: 'Boşluk bırakın, otomatik virgül eklenecek',
        prefixIcon: Icon(Icons.format_list_bulleted, color: Colors.green.shade600),
        focusColor: Colors.green.shade600,
      ),
    );
  }

  Widget _buildExistingWordsFromSynonyms() {
    if (_synonymsController.text.isEmpty) return const SizedBox.shrink();
    
    final existingWords = widget.findExistingWordsFromSynonyms(_synonymsController.text);
    if (existingWords.isEmpty) return const SizedBox.shrink();
    
    return Column(
      children: existingWords.map<Widget>((word) {
        final matchedSynonym = widget.findMatchedSynonym(word, _synonymsController.text);
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ExistingWordWidget(
            entry: word,
            wordEntries: widget.wordEntries,
            matchedSynonym: matchedSynonym,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRelatedWordsInfo() {
    final relatedWords = widget.getRelatedWords();
    if (relatedWords.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.blue.shade800.withOpacity(0.3)
            : AppColors.lightBlue,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.blue.shade600
              : Colors.blue.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.link, size: 16, color: Colors.blue.shade600),
              const SizedBox(width: 4),
              Text(
                'İlgili kelimeler bulundu:',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: relatedWords.map<Widget>((word) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.blue.shade700.withOpacity(0.3)
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  word.englishWord,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.blue.shade200
                        : Colors.blue.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          Text(
            'Bu kelimeler eklendikten sonra en üste taşınacak',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? Colors.blue.shade300
                  : Colors.blue.shade600,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationField() {
    return TextField(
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
    );
  }

  Widget _buildAddButton() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, AppColors.darkBlue],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _handleAddWord,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text(
              'Kelime Ekle',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
                  ),
                ],
              ),
            ),
          );
  }

  @override
  void dispose() {
    _wordController.removeListener(_onWordChanged);
    _synonymsController.removeListener(_onSynonymsChanged);
    _wordController.dispose();
    _synonymsController.dispose();
    _translationController.dispose();
    super.dispose();
  }
}