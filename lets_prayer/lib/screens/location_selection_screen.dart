import 'dart:ui';
import 'package:flutter/material.dart';
import '../data/cities_data.dart';
import '../services/location_service.dart';
import '../constants/colors.dart';

class LocationSelectionScreen extends StatefulWidget {
  const LocationSelectionScreen({super.key});

  @override
  State<LocationSelectionScreen> createState() => _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  String? selectedProvince;
  String? selectedDistrict;
  List<String> availableDistricts = [];
  final TextEditingController _searchController = TextEditingController();
  List<String> filteredProvinces = [];
  List<String> filteredDistricts = [];

  @override
  void initState() {
    super.initState();
    _loadSavedLocation();
    filteredProvinces = CitiesData.provinces;
    _searchController.addListener(_filterProvinces);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedLocation() async {
    final province = await LocationService.getProvince();
    final district = await LocationService.getDistrict();
    
    setState(() {
      selectedProvince = province;
      selectedDistrict = district;
      availableDistricts = CitiesData.getDistricts(province);
      filteredDistricts = availableDistricts;
    });
  }

  void _filterProvinces() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredProvinces = CitiesData.provinces;
      } else {
        filteredProvinces = CitiesData.provinces
            .where((province) => province.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _onProvinceSelected(String province) {
    setState(() {
      selectedProvince = province;
      availableDistricts = CitiesData.getDistricts(province);
      filteredDistricts = availableDistricts;
      // İl seçildiğinde ilk ilçeyi otomatik seç
      selectedDistrict = availableDistricts.isNotEmpty ? availableDistricts[0] : null;
      _searchController.clear();
    });
    
    // İl seçildiğinde ilk ilçeyi otomatik kaydet ve vakitleri güncelle
    if (selectedDistrict != null) {
      _saveAndUpdateSilently();
    }
  }

  void _filterDistricts(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredDistricts = availableDistricts;
      } else {
        filteredDistricts = availableDistricts
            .where((district) => district.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  // Sessizce kaydet (ekrandan çıkma, sadece kaydet)
  Future<void> _saveAndUpdateSilently() async {
    if (selectedProvince != null) {
      await LocationService.setProvince(selectedProvince!);
      if (selectedDistrict != null) {
        await LocationService.setDistrict(selectedDistrict!);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Konum güncellendi: $selectedProvince${selectedDistrict != null ? ' - $selectedDistrict' : ''}'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // Kaydet ve ekrandan çık (vakitleri güncelle)
  Future<void> _saveAndUpdate() async {
    if (selectedProvince != null) {
      await LocationService.setProvince(selectedProvince!);
      if (selectedDistrict != null) {
        await LocationService.setDistrict(selectedDistrict!);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Konum kaydedildi: $selectedProvince${selectedDistrict != null ? ' - $selectedDistrict' : ''}'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
        // Vakitleri güncellemek için true döndür
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _saveLocation() async {
    await _saveAndUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İl ve İlçe Seçimi"),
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
          SafeArea(
            child: Column(
              children: [
                // İl seçimi
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    color: Colors.white.withOpacity(0.95),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'İl Seçin',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'İl ara...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          if (selectedProvince != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.location_city, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Seçili: $selectedProvince',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                
                // İl listesi
                Expanded(
                  flex: 2,
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: Colors.white.withOpacity(0.95),
                    child: ListView.builder(
                      itemCount: filteredProvinces.length,
                      itemBuilder: (context, index) {
                        final province = filteredProvinces[index];
                        final isSelected = province == selectedProvince;
                        
                        return ListTile(
                          leading: Icon(
                            isSelected ? Icons.check_circle : Icons.location_city,
                            color: isSelected ? AppColors.success : AppColors.textSecondary,
                          ),
                          title: Text(
                            province,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                          onTap: () => _onProvinceSelected(province),
                        );
                      },
                    ),
                  ),
                ),
                
                // İlçe seçimi
                if (selectedProvince != null && availableDistricts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      color: Colors.white.withOpacity(0.95),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'İlçe Seçin',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              decoration: InputDecoration(
                                hintText: 'İlçe ara...',
                                prefixIcon: const Icon(Icons.search),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: _filterDistricts,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      color: Colors.white.withOpacity(0.95),
                      child: ListView.builder(
                        itemCount: filteredDistricts.length,
                        itemBuilder: (context, index) {
                          final district = filteredDistricts[index];
                          final isSelected = district == selectedDistrict;
                          
                          return ListTile(
                            leading: Icon(
                              isSelected ? Icons.check_circle : Icons.location_on,
                              color: isSelected ? AppColors.success : AppColors.textSecondary,
                            ),
                            title: Text(
                              district,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                              ),
                            ),
                            onTap: () async {
                              setState(() {
                                selectedDistrict = district;
                              });
                              // İlçe seçildiğinde otomatik kaydet ve vakitleri güncelle
                              await _saveAndUpdate();
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
                
                // Kaydet butonu
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: selectedProvince != null ? _saveLocation : null,
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'Konumu Kaydet',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

