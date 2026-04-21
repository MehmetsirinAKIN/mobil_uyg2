import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../constants/app_colors.dart';
import '../services/tts_service.dart';

class LearningWordCard extends StatefulWidget {
  final WordEntry word;
  final Function(LearningStatus) onStatusUpdate;

  const LearningWordCard({
    super.key,
    required this.word,
    required this.onStatusUpdate,
  });

  @override
  State<LearningWordCard> createState() => _LearningWordCardState();
}

class _LearningWordCardState extends State<LearningWordCard>
    with SingleTickerProviderStateMixin {
  bool _showTranslation = false;
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;
  final ITtsService _ttsService = TtsService();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (!_showTranslation) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
    setState(() {
      _showTranslation = !_showTranslation;
    });
  }

  Future<void> _speakWord() async {
    if (_isSpeaking) {
      await _ttsService.stop();
      setState(() {
        _isSpeaking = false;
      });
    } else {
      setState(() {
        _isSpeaking = true;
      });
      
      await _ttsService.speak(widget.word.englishWord);
      
      // Konuşma bitince durumu güncelle
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
      }
    }
  }

  Future<void> _speakSynonym(String synonym) async {
    await _ttsService.stop(); // Önceki konuşmayı durdur
    await _ttsService.speak(synonym);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ana kelime kartı
          GestureDetector(
            onTap: _flipCard,
            child: AnimatedBuilder(
              animation: _flipAnimation,
              builder: (context, child) {
                final isShowingFront = _flipAnimation.value < 0.5;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(_flipAnimation.value * 3.14159),
                  child: isShowingFront ? _buildFrontCard() : _buildBackCard(),
                );
              },
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Durum seçim butonları
          _buildStatusButtons(),
          
          const SizedBox(height: 16),
          
          // Yardım metni
          _buildHelpText(),
        ],
      ),
    );
  }

  Widget _buildFrontCard() {
    return Container(
      width: double.infinity,
      height: 300,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade200, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ana kelime + ses butonu
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.word.englishWord,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _speakWord,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Icon(
                    _isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                    size: 24,
                    color: _isSpeaking ? Colors.blue.shade700 : Colors.blue.shade600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Eş anlamlılar
          if (widget.word.synonyms.isNotEmpty) ...[
            Text(
              'Eş Anlamlılar:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: widget.word.synonyms.asMap().entries.map((entry) {
                final index = entry.key;
                final synonym = entry.value;
                final color = AppColors.synonymColors[index % AppColors.synonymColors.length];
                
                return GestureDetector(
                  onTap: () => _speakSynonym(synonym),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          synonym,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.volume_up_outlined,
                          size: 14,
                          color: color,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          
          const SizedBox(height: 24),
          
          // Çevirme talimatı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app, color: Colors.blue.shade600, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Çeviriyi görmek için dokunun',
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: Container(
        width: double.infinity,
        height: 300,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green.shade200, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.translate,
              color: Colors.green.shade600,
              size: 40,
            ),
            
            const SizedBox(height: 16),
            
            // Türkçe çeviri
            Text(
              widget.word.turkishTranslation,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            // Geri çevirme talimatı
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app, color: Colors.green.shade600, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Kelimeyi görmek için dokunun',
                    style: TextStyle(
                      color: Colors.green.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatusButton(
          'Bilmiyorum',
          Icons.help_outline,
          Colors.red,
          LearningStatus.unknown,
        ),
        _buildStatusButton(
          'Kararsızım',
          Icons.psychology,
          Colors.orange,
          LearningStatus.uncertain,
        ),
        _buildStatusButton(
          'Biliyorum',
          Icons.check_circle_outline,
          Colors.green,
          LearningStatus.known,
        ),
      ],
    );
  }

  Widget _buildStatusButton(
    String label,
    IconData icon,
    Color color,
    LearningStatus status,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: () => widget.onStatusUpdate(status),
          icon: Icon(icon, size: 20),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withOpacity(0.1),
            foregroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: color, width: 2),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  Widget _buildHelpText() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        'Kelimeyi inceleyin ve ne kadar iyi bildiğinizi seçin.\nSeçiminiz gelecekteki pratiklerde dikkate alınacak.',
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}