
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/place_providers.dart';
import 'detail_screen.dart';

const Color favoriteBrown = Color(0xFF594536);
const Color favoriteCream = Color(0xFFF5EFE6);
const Color favoriteSoftBrown = Color(0xFF9B8065);

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Widget _buildPlaceImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return _buildPlaceholder();
    }

    if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: 105,
        height: 105,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }

    return Image.asset(
      imageUrl,
      width: 105,
      height: 105,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 105,
      height: 105,
      color: favoriteCream,
      child: const Icon(
        Icons.local_cafe,
        color: favoriteBrown,
        size: 38,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: favoriteCream,
      appBar: AppBar(
        backgroundColor: favoriteCream,
        elevation: 0,
        title: const Text(
          'My Favorites',
          style: TextStyle(
            color: favoriteBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<PlaceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: favoriteBrown,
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

          final favorites = provider.favoritePlaces;

          if (favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.favorite_border,
                      size: 75,
                      color: favoriteSoftBrown,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Favorites Yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: favoriteBrown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tempat favorit kamu akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: favoriteSoftBrown,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final place = favorites[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DetailScreen(place: place);
                        },
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(16),
                        ),
                        child: _buildPlaceImage(place.imageUrl),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: favoriteBrown,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                place.category,
                                style: const TextStyle(
                                  color: favoriteSoftBrown,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: favoriteSoftBrown,
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      place.location,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: favoriteSoftBrown,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus dari favorit',
                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          context
                              .read<PlaceProvider>()
                              .toggleFavorite(place);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
