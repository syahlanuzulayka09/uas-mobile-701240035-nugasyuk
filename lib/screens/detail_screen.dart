
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../providers/place_providers.dart';

const Color detailBrown = Color(0xFF594536);
const Color detailCream = Color(0xFFF5EFE6);
const Color detailSoftBrown = Color(0xFF9B8065);

class DetailScreen extends StatelessWidget {
  final Place place;

  const DetailScreen({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaceProvider>(
      builder: (context, provider, child) {
        Place currentPlace = place;

        for (final item in provider.places) {
          if (item.id == place.id) {
            currentPlace = item;
            break;
          }
        }

        return Scaffold(
          backgroundColor: detailCream,
          appBar: AppBar(
            backgroundColor: detailCream,
            elevation: 0,
            title: const Text(
              'Place Details',
              style: TextStyle(
                color: detailBrown,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  provider.toggleFavorite(currentPlace);
                },
                icon: Icon(
                  currentPlace.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: currentPlace.isFavorite
                      ? Colors.redAccent
                      : detailBrown,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 190,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8C3A5),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.local_cafe_rounded,
                    size: 85,
                    color: detailBrown,
                  ),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8C3A5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentPlace.category,
                    style: const TextStyle(
                      color: detailBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  currentPlace.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: detailBrown,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: detailSoftBrown,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        currentPlace.location,
                        style: const TextStyle(
                          color: detailSoftBrown,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                const Text(
                  'About This Place',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: detailBrown,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  currentPlace.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: detailSoftBrown,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Address',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: detailBrown,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.map_outlined,
                        color: detailBrown,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          currentPlace.address,
                          style: const TextStyle(
                            color: detailSoftBrown,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      provider.toggleFavorite(currentPlace);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: detailBrown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      currentPlace.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                    ),
                    label: Text(
                      currentPlace.isFavorite
                          ? 'Remove from Favorites'
                          : 'Add to Favorites',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
