
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/place_providers.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/manage_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => PlaceProvider()..loadPlaces(),
      child: const NugasYukApp(),
    ),
  );
}

const Color cream = Color(0xFFF5EFE6);
const Color brown = Color(0xFF594536);
const Color beige = Color(0xFFD8C3A5);
const Color softBrown = Color(0xFF9B8065);

class NugasYukApp extends StatelessWidget {
  const NugasYukApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NugasYuk',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: brown),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  String _homeSearchQuery = '';

  // Membuka halaman login pengelola.
  Future<void> _openManagerLogin() async {
    final loginSuccess = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );

    if (!mounted) return;

    if (loginSuccess == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ManageScreen(),
        ),
      );
    }
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: ListView(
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
                  color: brown,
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
                      color: brown,
                    ),
                  ),
                  Text(
                    'Your cozy study companion',
                    style: TextStyle(
                      fontSize: 11,
                      color: softBrown,
                    ),
                  ),
                ],
              ),
              const Spacer(),

              // Akses login pengelola
              IconButton(
                tooltip: 'Login Pengelola',
                onPressed: _openManagerLogin,
                icon: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_outline,
                    color: brown,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Greeting
          const Text(
            'Hello, Student! ☕',
            style: TextStyle(
              fontSize: 15,
              color: softBrown,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find your cozy\nstudy spot.',
            style: TextStyle(
              fontSize: 30,
              height: 1.25,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Temukan tempat nyaman untuk belajar dan menyelesaikan tugasmu.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: softBrown,
            ),
          ),

          const SizedBox(height: 24),

          // Search
          TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              setState(() {
                _homeSearchQuery = value;
                _selectedIndex = 1;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari tempat nugas...',
              hintStyle: const TextStyle(color: softBrown),
              prefixIcon: const Icon(
                Icons.search,
                color: brown,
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
          const SectionTitle(title: 'Explore Categories'),
          const SizedBox(height: 15),

          const Row(
            children: [
              CategoryItem(
                icon: Icons.coffee_rounded,
                title: 'Cafe',
              ),
              SizedBox(width: 12),
              CategoryItem(
                icon: Icons.local_library_rounded,
                title: 'Library',
              ),
              SizedBox(width: 12),
              CategoryItem(
                icon: Icons.workspaces_outline,
                title: 'Coworking',
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Recommendations
          Row(
            children: [
              const Expanded(
                child: SectionTitle(
                  title: 'Popular Study Spots',
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                },
                child: const Text(
                  'See all',
                  style: TextStyle(color: brown),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          const PlaceCard(
            icon: Icons.local_cafe_rounded,
            name: 'Cozy Coffee Space',
            location: 'Jambi City',
            category: 'Cafe',
          ),

          const PlaceCard(
            icon: Icons.menu_book_rounded,
            name: 'Quiet Reading Corner',
            location: 'Jambi City',
            category: 'Library',
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      ExploreScreen(initialQuery: _homeSearchQuery),
      const FavoritesScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: brown,
        unselectedItemColor: softBrown,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}

// Section title
class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: brown,
      ),
    );
  }
}

// Category item
class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const CategoryItem({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: brown, size: 27),
            const SizedBox(height: 9),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: brown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Place card
class PlaceCard extends StatelessWidget {
  final IconData icon;
  final String name;
  final String location;
  final String category;

  const PlaceCard({
    super.key,
    required this.icon,
    required this.name,
    required this.location,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: cream,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              size: 32,
              color: brown,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 12,
                    color: softBrown,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 11,
                    color: softBrown,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: softBrown,
          ),
        ],
      ),
    );
  }
}
