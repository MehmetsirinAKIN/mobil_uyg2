import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../constants/colors.dart';
import 'prayer_detail_screen.dart';
import 'ablution_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    
    final favorites = await FavoritesServiceV2.getFavoritesList();
    
    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
  }

  Future<void> _removeFavorite(String id) async {
    await FavoritesServiceV2.removeFavorite(id);
    _loadFavorites();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Favorilerden kaldırıldı')),
      );
    }
  }

  void _onFavoriteTap(Map<String, dynamic> favorite) {
    final id = favorite['id'] as String;
    
    // ID'ye göre uygun ekrana yönlendir
    if (id.startsWith('prayer_')) {
      final prayerName = id.replaceFirst('prayer_', '');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PrayerDetailScreen(prayerName: prayerName),
        ),
      );
    } else if (id.startsWith('abdest_')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AblutionScreen()),
      );
    }
    // Diğer tipler için detay ekranı gösterilebilir
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorilerim"),
        backgroundColor: AppColors.primary,
        actions: [
          if (_favorites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _showClearAllDialog(),
              tooltip: 'Tümünü Temizle',
            ),
        ],
      ),
      body: Stack(
        children: [
          // Arka plan
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // İçerik
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _favorites.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 64,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Henüz favori eklenmemiş',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Arama ekranından favori ekleyebilirsiniz',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFavorites,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _favorites.length,
                        itemBuilder: (context, index) {
                          return _buildFavoriteCard(_favorites[index]);
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildFavoriteCard(Map<String, dynamic> favorite) {
    final id = favorite['id'] as String;
    final title = favorite['title'] as String? ?? '';
    final subtitle = favorite['subtitle'] as String? ?? '';
    final date = favorite['date'] as String? ?? '';
    
    // Tip belirleme ve ikon/renk
    IconData icon = Icons.favorite;
    Color color = AppColors.primary;
    
    if (id.startsWith('dua_')) {
      icon = Icons.menu_book;
      color = AppColors.accent;
    } else if (id.startsWith('prayer_') || id.startsWith('prayer_step_')) {
      icon = Icons.mosque;
      color = AppColors.primary;
    } else if (id.startsWith('abdest_')) {
      icon = Icons.water_drop;
      color = AppColors.info;
    } else if (id.startsWith('quiz_')) {
      icon = Icons.quiz;
      color = AppColors.warning;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white.withOpacity(0.95),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
            if (date.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                _formatDate(date),
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _removeFavorite(id),
        ),
        onTap: () => _onFavoriteTap(favorite),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          if (difference.inMinutes == 0) {
            return 'Az önce';
          }
          return '${difference.inMinutes} dakika önce';
        }
        return '${difference.inHours} saat önce';
      } else if (difference.inDays == 1) {
        return 'Dün';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} gün önce';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return '';
    }
  }

  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tüm Favorileri Temizle'),
        content: const Text(
          'Tüm favorileri silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              for (final favorite in _favorites) {
                await FavoritesServiceV2.removeFavorite(favorite['id'] as String);
              }
              Navigator.pop(context);
              _loadFavorites();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tüm favoriler temizlendi')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Temizle'),
          ),
        ],
      ),
    );
  }
}

