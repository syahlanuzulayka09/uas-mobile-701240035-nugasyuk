
import 'package:flutter/material.dart';

import '../services/database_helper.dart';
import 'favorites_screen.dart';
import 'reviews_screen.dart';

const Color profileBrown = Color(0xFF594536);
const Color profileCream = Color(0xFFF5EFE6);
const Color profileSoftBrown = Color(0xFF9B8065);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController =
      TextEditingController();

  String _userName = 'Pengguna NugasYuk';
  bool _isLoading = true;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final name = await DatabaseHelper.instance.getSetting(
      'user_name',
    );

    if (!mounted) return;

    setState(() {
      if (name != null && name.trim().isNotEmpty) {
        _userName = name;
      }

      _nameController.text = _userName;
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama tidak boleh kosong.'),
        ),
      );
      return;
    }

    await DatabaseHelper.instance.saveSetting(
      'user_name',
      name,
    );

    if (!mounted) return;

    setState(() {
      _userName = name;
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nama profil berhasil disimpan.'),
      ),
    );
  }

  void _cancelEdit() {
    setState(() {
      _nameController.text = _userName;
      _isEditing = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Widget _buildMenu({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: profileBrown),
        title: Text(
          title,
          style: const TextStyle(
            color: profileBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: profileSoftBrown,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'NugasYuk',
      applicationVersion: '1.0.0',
      applicationLegalese:
          'Aplikasi rekomendasi tempat nugas di Kota Jambi.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: profileCream,
      appBar: AppBar(
        backgroundColor: profileCream,
        foregroundColor: profileBrown,
        elevation: 0,
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: profileBrown,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 42,
                        backgroundColor: profileCream,
                        child: Icon(
                          Icons.person_rounded,
                          size: 48,
                          color: profileBrown,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _userName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: profileBrown,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Pengguna NugasYuk',
                        style: TextStyle(
                          color: profileSoftBrown,
                        ),
                      ),
                      const SizedBox(height: 18),

                      if (!_isEditing)
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _isEditing = true;
                            });
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit Profil'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: profileBrown,
                          ),
                        )
                      else ...[
                        TextField(
                          controller: _nameController,
                          maxLength: 30,
                          decoration: InputDecoration(
                            labelText: 'Nama pengguna',
                            hintText: 'Masukkan nama kamu',
                            filled: true,
                            fillColor: profileCream,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _cancelEdit,
                                child: const Text('Batal'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: profileBrown,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Simpan'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Aktivitas Saya',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: profileBrown,
                  ),
                ),
                const SizedBox(height: 10),

                _buildMenu(
                  icon: Icons.favorite_border,
                  title: 'Favorit Saya',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FavoritesScreen(),
                      ),
                    );
                  },
                ),

                _buildMenu(
                  icon: Icons.rate_review_outlined,
                  title: 'Ulasan Saya',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReviewsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),

                const Text(
                  'Informasi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: profileBrown,
                  ),
                ),
                const SizedBox(height: 10),

                _buildMenu(
                  icon: Icons.info_outline,
                  title: 'Tentang NugasYuk',
                  onTap: _showAbout,
                ),

                _buildMenu(
                  icon: Icons.help_outline,
                  title: 'Panduan Penggunaan',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Panduan NugasYuk'),
                        content: const Text(
                          'Jelajahi tempat nugas melalui Explore, '
                          'simpan tempat favorit, dan berikan ulasan '
                          'setelah mengunjungi tempat tersebut.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context),
                            child: const Text('Mengerti'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
