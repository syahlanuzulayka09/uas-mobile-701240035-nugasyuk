
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    if (content.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: detailBrown, size: 23),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: detailBrown,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  content,
                  style: const TextStyle(
                    color: detailSoftBrown,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceImage(String imageUrl) {
    final image = imageUrl.trim();

    if (image.isEmpty) {
      return _buildImagePlaceholder();
    }

    final isNetworkImage =
        image.startsWith('http://') || image.startsWith('https://');

    return Image(
      image: isNetworkImage
          ? NetworkImage(image)
          : AssetImage(image) as ImageProvider,
      width: double.infinity,
      height: 210,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildImagePlaceholder();
      },
    );
  }

  Future<void> _openMaps(
    BuildContext context,
    String mapsUrl,
  ) async {
    final uri = Uri.tryParse(mapsUrl.trim());

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link Google Maps tidak valid.'),
        ),
      );
      return;
    }

    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka Google Maps.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan saat membuka Maps.'),
          ),
        );
      }
    }
  }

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
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: _buildPlaceImage(currentPlace.imageUrl),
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

                const SizedBox(height: 12),

                _buildInfoCard(
                  icon: Icons.map_outlined,
                  title: 'Alamat Lengkap',
                  content: currentPlace.address,
                ),

                const SizedBox(height: 12),

                const Text(
                  'Additional Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: detailBrown,
                  ),
                ),

                const SizedBox(height: 14),

                _buildInfoCard(
                  icon: Icons.access_time,
                  title: 'Jam Operasional',
                  content: currentPlace.openingHours,
                ),

                _buildInfoCard(
                  icon: Icons.payments_outlined,
                  title: 'Kisaran Harga',
                  content: currentPlace.priceRange,
                ),

                _buildInfoCard(
                  icon: Icons.chair_alt_outlined,
                  title: 'Fasilitas',
                  content: currentPlace.facilities,
                ),

                _buildInfoCard(
                  icon: Icons.phone_outlined,
                  title: 'Kontak / Nomor Telepon',
                  content: currentPlace.contact,
                ),

                if (currentPlace.mapsUrl.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _openMaps(context, currentPlace.mapsUrl);
                      },
                      icon: const Icon(Icons.directions),
                      label: const Text('Lihat Lokasi di Google Maps'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: detailBrown,
                        side: const BorderSide(color: detailBrown),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],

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
                      padding: const EdgeInsets.symmetric(vertical: 15),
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

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 210,
      decoration: BoxDecoration(
        color: const Color(0xFFD8C3A5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Icon(
        Icons.local_cafe_rounded,
        size: 85,
        color: detailBrown,
      ),
    );
  }
}
