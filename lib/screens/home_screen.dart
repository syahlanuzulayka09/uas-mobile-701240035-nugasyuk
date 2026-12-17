
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/place_providers.dart';
import 'detail_screen.dart';
import 'explore_screen.dart';
import 'profile_screen.dart';

const Color homeBrown = Color(0xFF594536);
const Color homeCream = Color(0xFFF5EFE6);
const Color homeSoftBrown = Color(0xFF9B8065);

class HomeScreen extends StatelessWidget {
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onManagerLogin;
  final VoidCallback onSeeAll;

  const HomeScreen({
    super.key,
    required this.onSearchSubmitted,
    required this.onManagerLogin,
    required this.onSeeAll,
  });

  void _openCategory(BuildContext context, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExploreScreen(
          initialQuery: category,
        ),
      ),
    );
  }

  Widget _buildPlaceImage(String imageUrl) {
    final image = imageUrl.trim();

    if (image.isEmpty) {
      return _buildPlaceholder();
    }

    final isNetworkImage =
        image.startsWith('http://') ||
        image.startsWith('https://');

    return Image(
      image: isNetworkImage
          ? NetworkImage(image)
          : AssetImage(image) as ImageProvider,
      width: 70,
      height: 70,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 70,
      height: 70,
      color: homeCream,
      child: const Icon(
        Icons.place_rounded,
        color: homeBrown,
        size: 30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: homeCream,
      body: SafeArea(
        child: Consumer<PlaceProvider>(
          builder: (context, provider, child) {
            return ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 18,
              ),
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: homeBrown,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NugasYuk',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: homeBrown,
                          ),
                        ),
                        Text(
                          'Your cozy study companion',
                          style: TextStyle(
                            fontSize: 11,
                            color: homeSoftBrown,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),

                    // Tombol Profil Pengguna
                    IconButton(
                      tooltip: 'Profil Pengguna',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      icon: const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person_outline,
                          color: homeBrown,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Greeting
                const Text(
                  'Hello, Student! ☕',
                  style: TextStyle(
                    fontSize: 15,
                    color: homeSoftBrown,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Find your cozy\nstudy spot.',
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.25,
                    fontWeight: FontWeight.bold,
                    color: homeBrown,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Temukan tempat nyaman untuk belajar '
                  'dan menyelesaikan tugasmu.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: homeSoftBrown,
                  ),
                ),

                const SizedBox(height: 24),

                // Search
                TextField(
                  textInputAction: TextInputAction.search,
                  onSubmitted: onSearchSubmitted,
                  decoration: InputDecoration(
                    hintText: 'Cari tempat nugas...',
                    hintStyle: const TextStyle(
                      color: homeSoftBrown,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: homeBrown,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Categories
                const Text(
                  'Explore Categories',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: homeBrown,
                  ),
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _CategoryCard(
                        icon: Icons.coffee_rounded,
                        title: 'Cafe',
                        onTap: () {
                          _openCategory(context, 'Cafe');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CategoryCard(
                        icon: Icons.local_library_rounded,
                        title: 'Library',
                        onTap: () {
                          _openCategory(context, 'Library');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CategoryCard(
                        icon: Icons.workspaces_outline,
                        title: 'Coworking',
                        onTap: () {
                          _openCategory(context, 'Coworking');
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Popular Study Spots
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Popular Study Spots',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: homeBrown,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAll,
                      child: const Text(
                        'See all',
                        style: TextStyle(
                          color: homeBrown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(25),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: homeBrown,
                      ),
                    ),
                  )
                else if (provider.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: homeSoftBrown,
                      ),
                    ),
                  )
                else if (provider.places.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(25),
                    child: Text(
                      'Belum ada tempat yang tersedia.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: homeSoftBrown,
                      ),
                    ),
                  )
                else
                  ...provider.places.take(5).map((place) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(
                                place: place,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  width: 70,
                                  height: 70,
                                  child: _buildPlaceImage(
                                    place.imageUrl,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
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
                                        fontSize: 14,
                                        color: homeBrown,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      place.location,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: homeSoftBrown,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      place.category,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: homeSoftBrown,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: homeSoftBrown,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(
                icon,
                color: homeBrown,
                size: 28,
              ),
              const SizedBox(height: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: homeBrown,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
