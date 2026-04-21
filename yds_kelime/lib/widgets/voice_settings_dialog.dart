import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../services/tts_service.dart';

class VoiceSettingsDialog extends StatefulWidget {
  const VoiceSettingsDialog({super.key});

  @override
  State<VoiceSettingsDialog> createState() => _VoiceSettingsDialogState();
}

class _VoiceSettingsDialogState extends State<VoiceSettingsDialog> {
  final ITtsService _ttsService = TtsService();
  String _selectedGender = 'male';
  double _speechRate = 0.5;
  double _pitch = 0.8;
  double _volume = 0.8;
  
  Timer? _testTimer;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _debugVoices();
  }

  Future<void> _debugVoices() async {
    // Debug için mevcut sesleri listele
    await _ttsService.debugVoices();
  }

  @override
  void dispose() {
    _testTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedGender = prefs.getString('voice_gender') ?? 'male';
      _speechRate = prefs.getDouble('speech_rate') ?? 0.5;
      _pitch = prefs.getDouble('pitch') ?? 0.8;
      _volume = prefs.getDouble('volume') ?? 0.8;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('voice_gender', _selectedGender);
    await prefs.setDouble('speech_rate', _speechRate);
    await prefs.setDouble('pitch', _pitch);
    await prefs.setDouble('volume', _volume);
  }

  void _testVoiceWithDelay() {
    _testTimer?.cancel();
    _testTimer = Timer(const Duration(milliseconds: 500), () async {
      await _applyCurrentSettings();
      await _ttsService.speak("How does my voice sound?");
    });
  }

  Future<void> _applyCurrentSettings() async {
    try {
      print('Applying voice settings: gender=$_selectedGender, rate=$_speechRate, volume=$_volume, pitch=$_pitch');
      
      if (_selectedGender == 'male') {
        await _ttsService.setMaleVoice();
      } else {
        await _ttsService.setFemaleVoice();
      }
      await _ttsService.setSpeechRate(_speechRate);
      await _ttsService.setVolume(_volume);
      await _ttsService.setPitch(_pitch);
      
      print('Voice settings applied successfully');
    } catch (e) {
      print('Error applying current settings: $e');
    }
  }

  Future<void> _applySettings() async {
    try {
      await _saveSettings();
      await _applyCurrentSettings();
    } catch (e) {
      print('Error applying settings: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        constraints: BoxConstraints(
          maxWidth: 350,
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade800
                    : Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.settings_voice, 
                    color: Theme.of(context).textTheme.bodyLarge?.color, 
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Ses Ayarları',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Cinsiyet seçimi
                    _buildMinimalGenderSelection(),
                    const SizedBox(height: 20),
                    
                    // Konuşma hızı
                    _buildMinimalSlider(
                      title: 'Hız',
                      value: _speechRate,
                      onChanged: (value) {
                        setState(() {
                          _speechRate = value;
                        });
                        _testVoiceWithDelay();
                      },
                    ),
                    const SizedBox(height: 16),

                    // Ses seviyesi
                    _buildMinimalSlider(
                      title: 'Seviye',
                      value: _volume,
                      onChanged: (value) {
                        setState(() {
                          _volume = value;
                        });
                        _testVoiceWithDelay();
                      },
                    ),
                    const SizedBox(height: 16),

                    // Ses tonu
                    _buildMinimalSlider(
                      title: 'Ton',
                      value: _pitch,
                      min: 0.5,
                      max: 2.0,
                      onChanged: (value) {
                        setState(() {
                          _pitch = value;
                        });
                        _testVoiceWithDelay();
                      },
                    ),
                    const SizedBox(height: 20),

                    // Test butonu
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await _ttsService.speak("Hello, this is a test of your voice settings");
                        },
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Sesi Test Et'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'İptal',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      await _applySettings();
                      await _ttsService.reloadSettings();
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ayarlar kaydedildi'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Kaydet'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMinimalGenderSelection() {
    return Row(
      children: [
        Expanded(
          child: _buildMinimalGenderOption('Erkek', 'male'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMinimalGenderOption('Kadın', 'female'),
        ),
      ],
    );
  }

  Widget _buildMinimalGenderOption(String title, String value) {
    final isSelected = _selectedGender == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = value;
        });
        _testVoiceWithDelay();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? (Theme.of(context).brightness == Brightness.dark 
                  ? Colors.blue.shade800.withOpacity(0.3)
                  : Colors.blue.shade50)
              : (Theme.of(context).brightness == Brightness.dark 
                  ? Colors.grey.shade700
                  : Colors.grey.shade50),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected 
                ? Colors.blue.shade300 
                : (Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey.shade600
                    : Colors.grey.shade300),
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.blue.shade700 : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMinimalSlider({
    required String title,
    required double value,
    required ValueChanged<double> onChanged,
    double min = 0.1,
    double max = 1.0,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.blue.shade400,
            inactiveTrackColor: Theme.of(context).brightness == Brightness.dark 
                ? Colors.grey.shade600
                : Colors.grey.shade300,
            thumbColor: Colors.blue.shade600,
            overlayColor: Colors.blue.withOpacity(0.1),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            trackHeight: 3,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) * 10).round(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}