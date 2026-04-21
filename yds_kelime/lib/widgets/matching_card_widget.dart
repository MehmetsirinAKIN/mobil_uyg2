import 'package:flutter/material.dart';
import '../models/matching_game.dart';

class MatchingCardWidget extends StatefulWidget {
  final MatchingCard card;
  final VoidCallback onTap;
  final bool isProcessing;

  const MatchingCardWidget({
    super.key,
    required this.card,
    required this.onTap,
    this.isProcessing = false,
  });

  @override
  State<MatchingCardWidget> createState() => _MatchingCardWidgetState();
}

class _MatchingCardWidgetState extends State<MatchingCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;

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
  void didUpdateWidget(MatchingCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Kart durumu değiştiğinde animasyonu güncelle
    if (widget.card.isFlipped != oldWidget.card.isFlipped) {
      if (widget.card.isFlipped) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isProcessing ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final isShowingFront = _flipAnimation.value < 0.5;
          
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_flipAnimation.value * 3.14159),
            child: isShowingFront ? _buildCardBack() : _buildCardFront(),
          );
        },
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade400,
            Colors.blue.shade600,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.help_outline,
          size: 40,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCardFront() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _getCardColor(),
          border: Border.all(
            color: widget.card.isSelected 
                ? Colors.orange 
                : widget.card.isMatched 
                    ? Colors.green 
                    : Colors.grey.shade300,
            width: widget.card.isSelected || widget.card.isMatched ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Ana içerik
            Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dil ikonu
                    Icon(
                      widget.card.type == MatchingCardType.english
                          ? Icons.language
                          : Icons.translate,
                      color: widget.card.type == MatchingCardType.english
                          ? Colors.blue.shade700
                          : Colors.red.shade700,
                      size: 20,
                    ),
                    const SizedBox(height: 8),
                    // Kelime metni
                    Text(
                      widget.card.content,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: _calculateFontSize(),
                        fontWeight: FontWeight.bold,
                        color: widget.card.isMatched 
                            ? Colors.green.shade800 
                            : Colors.black87,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            
            // Eşleşme durumu ikonu
            if (widget.card.isMatched)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              
            // Seçim durumu efekti
            if (widget.card.isSelected && !widget.card.isMatched)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.orange.withOpacity(0.2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getCardColor() {
    if (widget.card.isMatched) {
      return Colors.green.shade50;
    }
    
    return widget.card.type == MatchingCardType.english
        ? Colors.blue.shade50
        : Colors.red.shade50;
  }

  double _calculateFontSize() {
    final contentLength = widget.card.content.length;
    if (contentLength > 15) return 12;
    if (contentLength > 10) return 14;
    return 16;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}