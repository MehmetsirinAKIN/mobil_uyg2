import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/search_service.dart';
import '../services/favorites_service.dart';
import '../constants/colors.dart';
import 'prayer_detail_screen.dart';
import 'ablution_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<SearchResult> _results = [];
  String _selectedCategory = 'all';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Arama işlemi
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        final results = SearchService.search(query);
        final filtered = SearchService.filterByCategory(results, _selectedCategory);
        setState(() {
          _results = filtered;
          _isSearching = false;
        });
      }
    });
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _onSearchChanged();
  }

  Future<void> _toggleFavorite(SearchResult result) async {
    final isFavorite = await FavoritesServiceV2.isFavorite(result.id);
    
    if (isFavorite) {
      await FavoritesServiceV2.removeFavorite(result.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favorilerden kaldırıldı')),
        );
      }
    } else {
      await FavoritesServiceV2.addFavorite(
        result.id,
        result.title,
        result.subtitle,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favorilere eklendi')),
        );
      }
    }
    
    setState(() {});
  }

  void _onResultTap(SearchResult result) {
    switch (result.type) {
      case 'prayer':
        if (result.data?['prayerName'] != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PrayerDetailScreen(
                prayerName: result.data!['prayerName'],
              ),
            ),
          );
        }
        break;
      case 'abdest':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AblutionScreen()),
        );
        break;
      // Diğer tipler için detay ekranı gösterilebilir
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Arama"),
        backgroundColor: AppColors.primary,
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
          Column(
            children: [
              // Arama kutusu
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  color: Colors.white.withOpacity(0.95),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Ara... (dua, namaz, abdest)',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ),
              
              // Kategori filtreleri
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: SearchService.getCategories().map((category) {
                    final isSelected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_getCategoryName(category)),
                        selected: isSelected,
                        onSelected: (_) => _onCategoryChanged(category),
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
              
              // Sonuçlar
              Expanded(
                child: _isSearching
                    ? const Center(child: CircularProgressIndicator())
                    : _results.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 64,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _searchController.text.isEmpty
                                      ? 'Arama yapmak için yukarıya yazın'
                                      : 'Sonuç bulunamadı',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _results.length,
                            itemBuilder: (context, index) {
                              return _buildResultCard(_results[index]);
                            },
                          ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(SearchResult result) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white.withOpacity(0.95),
      child: ListTile(
        leading: Icon(
          _getTypeIcon(result.type),
          color: _getTypeColor(result.type),
        ),
        title: Text(
          result.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: result.subtitle != null && result.subtitle!.isNotEmpty
            ? Text(
                result.subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: FutureBuilder<bool>(
          future: FavoritesServiceV2.isFavorite(result.id),
          builder: (context, snapshot) {
            final isFavorite = snapshot.data ?? false;
            return IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : AppColors.textSecondary,
              ),
              onPressed: () => _toggleFavorite(result),
            );
          },
        ),
        onTap: () => _onResultTap(result),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'dua':
        return Icons.menu_book;
      case 'prayer':
        return Icons.mosque;
      case 'abdest':
        return Icons.water_drop;
      case 'quiz':
        return Icons.quiz;
      default:
        return Icons.info;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'dua':
        return AppColors.accent;
      case 'prayer':
        return AppColors.primary;
      case 'abdest':
        return AppColors.info;
      case 'quiz':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getCategoryName(String category) {
    switch (category) {
      case 'all':
        return 'Tümü';
      case 'dua':
        return 'Dualar';
      case 'prayer':
        return 'Namaz';
      case 'abdest':
        return 'Abdest';
      case 'quiz':
        return 'Quiz';
      default:
        return category;
    }
  }
}


