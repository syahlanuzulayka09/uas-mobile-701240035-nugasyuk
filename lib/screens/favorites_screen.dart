
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/place_providers.dart';
import 'detail_screen.dart';

const Color favoriteBrown = Color(0xFF594536);
const Color favoriteCream = Color(0xFFF5EFE6);
const Color favoriteSoftBrown = Color(0xFF9B8065);

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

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
            padding: const EdgeInsets.all(20),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final place = favorites[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: const CircleAvatar(
                    backgroundColor: favoriteCream,
                    child: Icon(
                      Icons.local_cafe,
                      color: favoriteBrown,
                    ),
                  ),
                  title: Text(
                    place.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: favoriteBrown,
                    ),
                  ),
                  subtitle: Text(
                    '${place.category} • ${place.location}',
                    style: const TextStyle(
                      color: favoriteSoftBrown,
                    ),
                  ),
                  trailing: IconButton(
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
