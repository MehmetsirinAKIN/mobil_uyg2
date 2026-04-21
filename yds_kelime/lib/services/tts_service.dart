import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ITtsService {
  Future<void> speak(String text);
  Future<void> stop();
  Future<void> setLanguage(String language);
  Future<void> setSpeechRate(double rate);
  Future<void> setVolume(double volume);
  Future<void> setPitch(double pitch);
  Future<List<dynamic>> getVoices();
  Future<void> setVoice(Map<String, String> voice);
  Future<void> setMaleVoice();
  Future<void> setFemaleVoice();
  Future<void> reloadSettings();
  Future<void> debugVoices();
}

class TtsService implements ITtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  Future<void> _initialize() async {
    if (_isInitialized) return;

    try {
      print('TTS: Starting initialization...');
      
      // Android için özel ayarlar
      await _flutterTts.awaitSpeakCompletion(true);
      await _flutterTts.setSharedInstance(true);
      
      // Dil kontrolü yapmadan direkt ayarla (emülatör için)
      try {
        await _flutterTts.setLanguage("en-US");
        print('TTS: Language set to en-US');
      } catch (e) {
        print('TTS: Failed to set en-US, trying en: $e');
        try {
          await _flutterTts.setLanguage("en");
          print('TTS: Language set to en');
        } catch (e2) {
          print('TTS: Failed to set any language: $e2');
        }
      }
      
      // Temel ayarları uygula
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(0.8);
      await _flutterTts.setPitch(0.8);
      print('TTS: Basic settings applied');
      
      _isInitialized = true;
      print('TTS: Initialization completed');
      
      // Kısa bekleme sonrası test
      await Future.delayed(const Duration(milliseconds: 500));
      await _testTts();
      
    } catch (e) {
      print('TTS initialization error: $e');
      // Minimal ayarlarla devam et
      _isInitialized = true;
      print('TTS: Minimal initialization completed');
    }
  }

  Future<void> _testTts() async {
    try {
      print('TTS: Testing with "Hello"');
      await _flutterTts.speak("Hello");
    } catch (e) {
      print('TTS: Test failed: $e');
    }
  }

  Future<void> _loadSavedSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Kaydedilmiş ayarları al
      String gender = prefs.getString('voice_gender') ?? 'male';
      double speechRate = prefs.getDouble('speech_rate') ?? 0.5;
      double pitch = prefs.getDouble('pitch') ?? 0.8;
      double volume = prefs.getDouble('volume') ?? 0.8;
      
      // Ayarları uygula
      await _flutterTts.setSpeechRate(speechRate);
      await _flutterTts.setVolume(volume);
      await _flutterTts.setPitch(pitch);
      
      // Cinsiyet seçimine göre ses ayarla
      if (gender == 'male') {
        await _setMaleVoice();
      } else {
        await _setFemaleVoice();
      }
      
    } catch (e) {
      print('Error loading saved settings: $e');
      // Varsayılan ayarları uygula
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(0.8);
      await _flutterTts.setPitch(0.8);
      await _setMaleVoice();
    }
  }

  Future<void> _setMaleVoice() async {
    try {
      // Mevcut sesleri al
      var voices = await _flutterTts.getVoices;
      
      if (voices != null && voices.isNotEmpty) {
        // Debug: Mevcut sesleri yazdır
        print('Available voices:');
        for (var voice in voices) {
          print('Name: ${voice['name']}, Locale: ${voice['locale']}');
        }
        
        // Önce İngilizce sesleri filtrele
        var englishVoices = voices.where((voice) {
          String locale = voice['locale']?.toString().toLowerCase() ?? '';
          return locale.contains('en-us') || locale.contains('en_us') || locale.contains('en');
        }).toList();
        
        print('English voices found: ${englishVoices.length}');
        
        // Erkek İngilizce sesler için arama (daha geniş arama)
        var maleVoices = englishVoices.where((voice) {
          String name = voice['name']?.toString().toLowerCase() ?? '';
          
          // Erkek ses isimleri (Android ve iOS için)
          return name.contains('male') ||
                 name.contains('man') ||
                 name.contains('david') ||
                 name.contains('alex') ||
                 name.contains('daniel') ||
                 name.contains('tom') ||
                 name.contains('aaron') ||
                 name.contains('arthur') ||
                 name.contains('bruce') ||
                 name.contains('fred') ||
                 name.contains('junior') ||
                 name.contains('ralph') ||
                 name.contains('nathan') ||
                 name.contains('jorge') ||
                 name.contains('diego') ||
                 name.contains('carlos') ||
                 // iOS erkek sesleri
                 name.contains('gordon') ||
                 name.contains('lee') ||
                 name.contains('reed') ||
                 name.contains('rishi') ||
                 name.contains('rocko') ||
                 // Android erkek sesleri
                 (!name.contains('female') && !name.contains('woman') && 
                  !name.contains('samantha') && !name.contains('victoria') && 
                  !name.contains('karen') && !name.contains('moira') && 
                  !name.contains('tessa') && !name.contains('veena') && 
                  !name.contains('fiona') && !name.contains('kate') && 
                  !name.contains('susan') && !name.contains('allison') &&
                  !name.contains('ava') && !name.contains('emma') &&
                  !name.contains('zoe') && !name.contains('nicky'));
        }).toList();
        
        print('Male voices found: ${maleVoices.length}');
        
        // Erkek ses bulunursa ayarla
        if (maleVoices.isNotEmpty) {
          var selectedVoice = maleVoices.first;
          await _flutterTts.setVoice({
            "name": selectedVoice['name'],
            "locale": selectedVoice['locale']
          });
          print('Male voice selected: ${selectedVoice['name']}');
        } else if (englishVoices.isNotEmpty) {
          // Erkek ses bulunamazsa ilk İngilizce sesi kullan
          var defaultVoice = englishVoices.first;
          await _flutterTts.setVoice({
            "name": defaultVoice['name'],
            "locale": defaultVoice['locale']
          });
          print('Default English voice selected: ${defaultVoice['name']}');
        } else {
          print('No English voice found, using system default');
        }
      } else {
        print('No voices available');
      }
    } catch (e) {
      print('Error setting male voice: $e');
    }
  }

  @override
  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    
    try {
      print('TTS: Speaking "$text"');
      await _initialize();
      
      // Önceki konuşmayı durdur
      await _flutterTts.stop();
      
      // Kısa bir bekleme
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Konuş
      var result = await _flutterTts.speak(text);
      print('TTS: Speak result: $result');
      
    } catch (e) {
      print('TTS speak error: $e');
      // Alternatif deneme
      try {
        await _flutterTts.setLanguage("en");
        await _flutterTts.speak(text);
        print('TTS: Fallback speak successful');
      } catch (e2) {
        print('TTS: Fallback speak also failed: $e2');
      }
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      print('TTS stop error: $e');
    }
  }

  @override
  Future<void> setLanguage(String language) async {
    try {
      await _initialize();
      await _flutterTts.setLanguage(language);
    } catch (e) {
      print('TTS setLanguage error: $e');
    }
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    try {
      await _initialize();
      await _flutterTts.setSpeechRate(rate);
    } catch (e) {
      print('TTS setSpeechRate error: $e');
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    try {
      await _initialize();
      await _flutterTts.setVolume(volume);
    } catch (e) {
      print('TTS setVolume error: $e');
    }
  }

  @override
  Future<void> setPitch(double pitch) async {
    try {
      await _initialize();
      await _flutterTts.setPitch(pitch);
    } catch (e) {
      print('TTS setPitch error: $e');
    }
  }

  // Mevcut dilleri al
  Future<List<dynamic>> getLanguages() async {
    try {
      await _initialize();
      return await _flutterTts.getLanguages;
    } catch (e) {
      print('TTS getLanguages error: $e');
      return [];
    }
  }

  // Mevcut ses motorlarını al
  Future<List<dynamic>> getEngines() async {
    try {
      await _initialize();
      return await _flutterTts.getEngines;
    } catch (e) {
      print('TTS getEngines error: $e');
      return [];
    }
  }

  // TTS durumunu kontrol et
  Future<bool> isLanguageAvailable(String language) async {
    try {
      await _initialize();
      return await _flutterTts.isLanguageAvailable(language);
    } catch (e) {
      print('TTS isLanguageAvailable error: $e');
      return false;
    }
  }

  @override
  Future<List<dynamic>> getVoices() async {
    try {
      await _initialize();
      return await _flutterTts.getVoices ?? [];
    } catch (e) {
      print('TTS getVoices error: $e');
      return [];
    }
  }

  @override
  Future<void> setVoice(Map<String, String> voice) async {
    try {
      await _initialize();
      await _flutterTts.setVoice(voice);
    } catch (e) {
      print('TTS setVoice error: $e');
    }
  }

  @override
  Future<void> setMaleVoice() async {
    await _setMaleVoice();
  }

  @override
  Future<void> setFemaleVoice() async {
    await _setFemaleVoice();
  }

  Future<void> _setFemaleVoice() async {
    try {
      await _initialize();
      var voices = await _flutterTts.getVoices;
      
      if (voices != null && voices.isNotEmpty) {
        // Önce İngilizce sesleri filtrele
        var englishVoices = voices.where((voice) {
          String locale = voice['locale']?.toString().toLowerCase() ?? '';
          return locale.contains('en-us') || locale.contains('en_us') || locale.contains('en');
        }).toList();
        
        var femaleVoices = englishVoices.where((voice) {
          String name = voice['name']?.toString().toLowerCase() ?? '';
          
          return name.contains('female') ||
                 name.contains('woman') ||
                 name.contains('samantha') ||
                 name.contains('victoria') ||
                 name.contains('karen') ||
                 name.contains('moira') ||
                 name.contains('tessa') ||
                 name.contains('veena') ||
                 name.contains('fiona') ||
                 name.contains('kate') ||
                 name.contains('susan') ||
                 name.contains('allison') ||
                 name.contains('ava') ||
                 name.contains('emma') ||
                 name.contains('zoe') ||
                 name.contains('nicky');
        }).toList();
        
        if (femaleVoices.isNotEmpty) {
          var selectedVoice = femaleVoices.first;
          await _flutterTts.setVoice({
            "name": selectedVoice['name'],
            "locale": selectedVoice['locale']
          });
          print('Female voice selected: ${selectedVoice['name']}');
        } else if (englishVoices.isNotEmpty) {
          // Kadın ses bulunamazsa ilk İngilizce sesi kullan
          var defaultVoice = englishVoices.first;
          await _flutterTts.setVoice({
            "name": defaultVoice['name'],
            "locale": defaultVoice['locale']
          });
          print('Default English voice selected: ${defaultVoice['name']}');
        }
      }
    } catch (e) {
      print('Error setting female voice: $e');
    }
  }

  @override
  Future<void> debugVoices() async {
    await printAvailableVoices();
  }

  @override
  Future<void> reloadSettings() async {
    await _loadSavedSettings();
  }

  // Ses listesini debug için yazdır
  Future<void> printAvailableVoices() async {
    try {
      var voices = await getVoices();
      print('=== Available TTS Voices ===');
      print('Total voices: ${voices.length}');
      
      // İngilizce sesleri filtrele
      var englishVoices = voices.where((voice) {
        String locale = voice['locale']?.toString().toLowerCase() ?? '';
        return locale.contains('en');
      }).toList();
      
      print('English voices: ${englishVoices.length}');
      
      for (var voice in englishVoices) {
        String name = voice['name']?.toString() ?? 'Unknown';
        String locale = voice['locale']?.toString() ?? 'Unknown';
        print('  - Name: $name, Locale: $locale');
      }
      print('=== End of Voice List ===');
    } catch (e) {
      print('Error printing voices: $e');
    }
  }
}