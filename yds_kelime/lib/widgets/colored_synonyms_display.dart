import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/word_entry.dart';
import '../services/tts_service.dart';

class ColoredSynonymsDisplay extends StatefulWidget {
  final WordEntry entry;

  const ColoredSynonymsDisplay({
    super.key,
    required this.entry,
  });

  @override
  State<ColoredSynonymsDisplay> createState() => _ColoredSynonymsDisplayState();
}

class _ColoredSynonymsDisplayState extends State<ColoredSynonymsDisplay> {
  final ITtsService _ttsService = TtsService();
  bool _isSpeaking = false;

  Future<void> _speakWord(String word) async {
    if (_isSpeaking) {
      await _ttsService.stop();
      setState(() {
        _isSpeaking = false;
      });
    } else {
      setState(() {
        _isSpeaking = true;
      });
      
      await _ttsService.speak(word);
      
      // Konuşma bitince durumu güncelle
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> synonymWidgets = [];
    
    // Ana kelimeyi ekle (siyah renkte) + ses butonu
    synonymWidgets.add(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _speakWord(widget.entry.englishWord),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.entry.englishWord,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                  size: 18,
                  color: _isSpeaking ? Colors.blue.shade600 : Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    
    // Eşittir işareti ekle
    synonymWidgets.add(
      const Text(
        ' = ',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    
    // Eş anlamlıları renkli olarak ekle
    for (int i = 0; i < widget.entry.synonyms.length; i++) {
      Color wordColor = AppColors.synonymColors[i % AppColors.synonymColors.length];
      
      synonymWidgets.add(
        GestureDetector(
          onTap: () => _speakWord(widget.entry.synonyms[i]),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.entry.synonyms[i],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: wordColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.volume_up_outlined,
                size: 14,
                color: wordColor,
              ),
            ],
          ),
        ),
      );
      
      // Son kelime değilse eşittir işareti ekle
      if (i < widget.entry.synonyms.length - 1) {
        synonymWidgets.add(
          const Text(
            ' = ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }
    
    return Wrap(
      children: synonymWidgets,
    );
  }
}