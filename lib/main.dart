
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/place_providers.dart';
import 'screens/home_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/reviews_screen.dart';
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: brown,
        ),
        fontFamily: 'Roboto',
      ),
      home: const StartPage(),
    );
  }
}

// ==========================================
// HALAMAN PILIHAN PENGGUNA DAN ADMIN
// ==========================================

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  Future<void> _openAdminLogin(BuildContext context) async {
    final loginSuccess = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );

    if (!context.mounted) return;

    if (loginSuccess == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ManageScreen(),
        ),
      );
    }
  }

  void _openUserHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: brown,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    size: 55,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'NugasYuk',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Your cozy study companion',
                  style: TextStyle(
                    fontSize: 14,
                    color: softBrown,
                  ),
                ),

                const SizedBox(height: 45),

                const Text(
                  'Selamat Datang!',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Silakan pilih jenis akses untuk melanjutkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: softBrown,
                  ),
                ),

                const SizedBox(height: 30),

                // Pilihan Pengguna
                _RoleCard(
                  icon: Icons.person_outline_rounded,
                  title: 'Pengguna',
                  description:
                      'Jelajahi tempat nyaman untuk mengerjakan tugas.',
                  onTap: () {
                    _openUserHome(context);
                  },
                ),

                const SizedBox(height: 16),

                // Pilihan Admin
                _RoleCard(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Admin',
                  description:
                      'Login khusus admin untuk mengelola data tempat NugasYuk.',
                  onTap: () {
                    _openAdminLogin(context);
                  },
                ),

                const SizedBox(height: 40),

                const Text(
                  '© 2026 NugasYuk',
                  style: TextStyle(
                    fontSize: 11,
                    color: softBrown,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// KOMPONEN PILIHAN AKSES
// ==========================================

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: brown,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: softBrown,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: softBrown,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// HALAMAN UTAMA PENGGUNA
// ==========================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String _homeSearchQuery = '';

  // Login pengelola tetap dipertahankan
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

  // Berpindah ke Explore
  void _openExplore() {
    setState(() {
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onSearchSubmitted: (value) {
          setState(() {
            _homeSearchQuery = value;
            _selectedIndex = 1;
          });
        },
        onManagerLogin: _openManagerLogin,
        onSeeAll: _openExplore,
      ),
      ExploreScreen(
        initialQuery: _homeSearchQuery,
      ),
      const ReviewsScreen(),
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
            icon: Icon(Icons.rate_review_outlined),
            label: 'Reviews',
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
