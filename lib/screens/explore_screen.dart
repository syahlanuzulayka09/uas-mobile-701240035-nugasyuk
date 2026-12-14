
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/place_providers.dart';
import 'detail_screen.dart';

const Color exploreBrown = Color(0xFF594536);
const Color exploreCream = Color(0xFFF5EFE6);
const Color exploreSoftBrown = Color(0xFF9B8065);

class ExploreScreen extends StatefulWidget {
  final String initialQuery;

  const ExploreScreen({
    super.key,
    this.initialQuery = '',
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late String searchQuery;
  late TextEditingController _searchController;
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();

    searchQuery = widget.initialQuery;
    _searchController = TextEditingController(
      text: searchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialQuery != widget.initialQuery) {
      searchQuery = widget.initialQuery;

      _searchController.value = TextEditingValue(
        text: searchQuery,
        selection: TextSelection.collapsed(
          offset: searchQuery.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      searchQuery = '';
    });
  }

  // Menampilkan foto dari asset lokal atau URL internet
  Widget _buildPlaceImage(String imageUrl) {
    final image = imageUrl.trim();

    if (image.isEmpty) {
      return _buildImagePlaceholder();
    }

    final isNetworkImage =
        image.startsWith('http://') ||
        image.startsWith('https://');

    return Image(
      image: isNetworkImage
          ? NetworkImage(image)
          : AssetImage(image) as ImageProvider,
      width: 65,
      height: 65,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildImagePlaceholder();
      },
    );
  }

  // Tampilan pengganti jika foto belum tersedia
  Widget _buildImagePlaceholder() {
    return Container(
      width: 65,
      height: 65,
      color: exploreCream,
      child: const Icon(
        Icons.place_rounded,
        color: exploreBrown,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: exploreCream,
      appBar: AppBar(
        backgroundColor: exploreCream,
        title: const Text(
          'Explore Places',
          style: TextStyle(
            color: exploreBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<PlaceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: exploreBrown,
              ),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
            );
          }

          if (provider.places.isEmpty) {
            return const Center(
              child: Text(
                'No places yet',
                style: TextStyle(
                  color: exploreSoftBrown,
                ),
              ),
            );
          }

          // Mengambil kategori yang tersedia
          final categories = [
            'All',
            ...{
              for (final place in provider.places)
                place.category.trim(),
            }.where((category) => category.isNotEmpty),
          ];

          // Filter berdasarkan kategori dan pencarian
          final filteredPlaces = provider.places.where((place) {
            final query = searchQuery.trim().toLowerCase();

            final matchesSearch =
                place.name.toLowerCase().contains(query) ||
                place.location.toLowerCase().contains(query) ||
                place.category.toLowerCase().contains(query) ||
                place.address.toLowerCase().contains(query);

            final matchesCategory =
                selectedCategory == 'All' ||
                place.category.toLowerCase() ==
                    selectedCategory.toLowerCase();

            return matchesSearch && matchesCategory;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search field
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  15,
                  20,
                  18,
                ),
                child: TextField(
                  controller: _searchController,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  keyboardType: TextInputType.text,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau lokasi tempat...',
                    hintStyle: const TextStyle(
                      color: exploreSoftBrown,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: exploreBrown,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: exploreSoftBrown,
                            ),
                            onPressed: _clearSearch,
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Category filter
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: exploreBrown,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected =
                        selectedCategory == category;

                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                      selectedColor: exploreBrown,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : exploreBrown,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              // Jumlah hasil
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),
                child: Text(
                  '${filteredPlaces.length} places found',
                  style: const TextStyle(
                    color: exploreSoftBrown,
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Daftar tempat
              Expanded(
                child: filteredPlaces.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 65,
                                color: exploreSoftBrown,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Place not found',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: exploreBrown,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Coba kata kunci atau kategori lain.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: exploreSoftBrown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          20,
                        ),
                        itemCount: filteredPlaces.length,
                        itemBuilder: (context, index) {
                          final place = filteredPlaces[index];

                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(
                              bottom: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(18),
                            ),
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsets.all(15),

                              // Foto tempat
                              leading: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(14),
                                child: _buildPlaceImage(
                                  place.imageUrl,
                                ),
                              ),

                              title: Text(
                                place.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: exploreBrown,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(
                                  top: 6,
                                ),
                                child: Text(
                                  '${place.location} • ${place.category}',
                                  style: const TextStyle(
                                    color: exploreSoftBrown,
                                  ),
                                ),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: exploreSoftBrown,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return DetailScreen(
                                        place: place,
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
