import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/text_formatter.dart';

class ColoredTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final Icon prefixIcon;
  final Color focusColor;

  const ColoredTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    required this.focusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextField(
          controller: controller,
          maxLines: null, // Çok satırlı giriş için
          keyboardType: TextInputType.multiline,
          style: const TextStyle(
            color: Colors.transparent,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            labelText: labelText,
            labelStyle: TextStyle(color: AppColors.darkGrey),
            hintText: hintText,
            hintStyle: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color, 
              fontSize: 12,
            ),
            prefixIcon: prefixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.lightGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: focusColor, width: 2),
            ),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark 
                ? Colors.grey.shade800
                : Colors.white,
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.only(left: 48, right: 12, top: 16, bottom: 16),
            child: IgnorePointer(
              child: RichText(
                text: _buildColoredTextSpan(context, controller.text),
              ),
            ),
          ),
        ),
      ],
    );
  }

  TextSpan _buildColoredTextSpan(BuildContext context, String text) {
    final words = TextFormatter.parseSynonyms(text);
    List<TextSpan> spans = [];
    
    for (int i = 0; i < words.length; i++) {
      Color wordColor = AppColors.synonymColors[i % AppColors.synonymColors.length];
      
      spans.add(
        TextSpan(
          text: words[i],
          style: TextStyle(
            color: wordColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      );
      
      if (i < words.length - 1) {
        spans.add(
          TextSpan(
            text: ', ',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        );
      }
    }
    
    return TextSpan(children: spans);
  }
}