class TextFormatter {
  static String formatSynonyms(String text) {
    // Enter tuşu (\n) ile virgül ekle
    String newText = text.replaceAll('\n', ', ');
    
    // Çift virgül varsa tek virgüle çevir
    newText = newText.replaceAll(', ,', ',');
    newText = newText.replaceAll(',,', ',');
    
    return newText;
  }

  static List<String> parseSynonyms(String text) {
    return text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}