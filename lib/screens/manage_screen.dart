
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../providers/place_providers.dart';
import 'detail_screen.dart';

const Color manageBrown = Color(0xFF594536);
const Color manageCream = Color(0xFFF5EFE6);
const Color manageSoftBrown = Color(0xFF9B8065);

class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: manageCream,
          title: const Text(
            'Logout Pengelola?',
            style: TextStyle(
              color: manageBrown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari halaman pengelola?',
            style: TextStyle(color: manageSoftBrown),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: manageSoftBrown),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: manageBrown,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true && context.mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _deletePlace(
    BuildContext context,
    Place place,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: manageCream,
          title: const Text('Delete Place?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus ${place.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true &&
        place.id != null &&
        context.mounted) {
      await context.read<PlaceProvider>().deletePlace(place.id!);
    }
  }

  Widget _placeIcon() {
    return Container(
      width: 55,
      height: 55,
      color: manageCream,
      child: const Icon(
        Icons.place_outlined,
        color: manageBrown,
      ),
    );
  }

  Widget _buildPlaceImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return _placeIcon();
    }

    if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: 55,
        height: 55,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeIcon(),
      );
    }

    return Image.asset(
      imageUrl,
      width: 55,
      height: 55,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _placeIcon(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: manageCream,
      appBar: AppBar(
        backgroundColor: manageCream,
        elevation: 0,
        title: const Text(
          'Manage Places',
          style: TextStyle(
            color: manageBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(
              Icons.logout_rounded,
              color: manageBrown,
              size: 19,
            ),
            label: const Text(
              'Logout',
              style: TextStyle(
                color: manageBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: manageBrown,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PlaceFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Place'),
      ),
      body: Consumer<PlaceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: manageBrown,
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
                'Belum ada tempat belajar.',
                style: TextStyle(color: manageSoftBrown),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: provider.places.length,
            itemBuilder: (context, index) {
              final place = provider.places[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _buildPlaceImage(place.imageUrl),
                  ),
                  title: Text(
                    place.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: manageBrown,
                    ),
                  ),
                  subtitle: Text(
                    '${place.category} • ${place.location}',
                    style: const TextStyle(
                      color: manageSoftBrown,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(place: place),
                      ),
                    );
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlaceFormScreen(place: place),
                          ),
                        );
                      } else if (value == 'delete') {
                        _deletePlace(context, place);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 10),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            Text('Delete'),
                          ],
                        ),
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

class PlaceFormScreen extends StatefulWidget {
  final Place? place;

  const PlaceFormScreen({
    super.key,
    this.place,
  });

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _addressController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _openingHoursController;
  late final TextEditingController _priceRangeController;
  late final TextEditingController _facilitiesController;
  late final TextEditingController _contactController;
  late final TextEditingController _mapsUrlController;

  bool _isSaving = false;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();

    final place = widget.place;

    _nameController = TextEditingController(text: place?.name ?? '');
    _locationController = TextEditingController(text: place?.location ?? '');
    _categoryController = TextEditingController(text: place?.category ?? '');
    _descriptionController = TextEditingController(text: place?.description ?? '');
    _addressController = TextEditingController(text: place?.address ?? '');
    _imageUrlController = TextEditingController(text: place?.imageUrl ?? '');
    _openingHoursController = TextEditingController(text: place?.openingHours ?? '');
    _priceRangeController = TextEditingController(text: place?.priceRange ?? '');
    _facilitiesController = TextEditingController(text: place?.facilities ?? '');
    _contactController = TextEditingController(text: place?.contact ?? '');
    _mapsUrlController = TextEditingController(text: place?.mapsUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _imageUrlController.dispose();
    _openingHoursController.dispose();
    _priceRangeController.dispose();
    _facilitiesController.dispose();
    _contactController.dispose();
    _mapsUrlController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }
    return null;
  }

  String? _validateOptionalUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final input = value.trim();

    // Menerima alamat gambar lokal dari folder assets.
    if (input.startsWith('assets/images/')) {
      return null;
    }

    // Menerima URL gambar dari internet.
    final uri = Uri.tryParse(input);

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Masukkan URL https:// atau lokasi assets/images/';
    }

    return null;
  }

  Future<void> _savePlace() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final place = Place(
      id: widget.place?.id,
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      category: _categoryController.text.trim(),
      description: _descriptionController.text.trim(),
      address: _addressController.text.trim(),
      isFavorite: widget.place?.isFavorite ?? false,
      imageUrl: _imageUrlController.text.trim(),
      openingHours: _openingHoursController.text.trim(),
      priceRange: _priceRangeController.text.trim(),
      facilities: _facilitiesController.text.trim(),
      contact: _contactController.text.trim(),
      mapsUrl: _mapsUrlController.text.trim(),
    );

    try {
      final provider = context.read<PlaceProvider>();

      if (_isEditing) {
        await provider.updatePlace(place);
      } else {
        await provider.addPlace(place);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan tempat: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ??
            (required ? _validateRequired : null),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: true,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          errorStyle: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: manageBrown,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: manageSoftBrown,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: manageCream,
      appBar: AppBar(
        backgroundColor: manageCream,
        title: Text(
          _isEditing ? 'Edit Place' : 'Add New Place',
          style: const TextStyle(
            color: manageBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                'Place Information',
                'Lengkapi informasi dasar tempat belajar.',
              ),
              _buildTextField(
                label: 'Nama Tempat',
                controller: _nameController,
                required: true,
              ),
              _buildTextField(
                label: 'Lokasi / Kecamatan',
                controller: _locationController,
                required: true,
                hint: 'Contoh: Telanaipura, Kota Jambi',
              ),
              _buildTextField(
                label: 'Kategori',
                controller: _categoryController,
                required: true,
                hint: 'Cafe, Library, Coworking',
              ),
              _buildTextField(
                label: 'Alamat Lengkap',
                controller: _addressController,
                required: true,
                maxLines: 2,
              ),
              _buildTextField(
                label: 'Deskripsi Tempat',
                controller: _descriptionController,
                required: true,
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              _sectionTitle(
                'Foto dan Informasi Tambahan',
                'Isi berdasarkan informasi tempat yang sudah diverifikasi.',
              ),
              _buildTextField(
                label: 'URL Foto Tempat',
                controller: _imageUrlController,
                validator: _validateOptionalUrl,
                hint: 'https://... atau assets/images/nama_foto.jpeg',
              ),
              _buildTextField(
                label: 'Jam Operasional',
                controller: _openingHoursController,
                hint: 'Contoh: 08.00–22.00 WIB',
              ),
              _buildTextField(
                label: 'Kisaran Harga',
                controller: _priceRangeController,
                hint: 'Contoh: Rp15.000–Rp35.000',
              ),
              _buildTextField(
                label: 'Fasilitas',
                controller: _facilitiesController,
                maxLines: 3,
                hint: 'Wi-Fi, stop kontak, AC, musala',
              ),
              _buildTextField(
                label: 'Kontak / Nomor Telepon',
                controller: _contactController,
                keyboardType: TextInputType.phone,
                hint: 'Nomor telepon atau Instagram',
              ),
              _buildTextField(
                label: 'Link Google Maps',
                controller: _mapsUrlController,
                validator: _validateOptionalUrl,
                hint: 'https://maps.google.com/...',
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _savePlace,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: manageBrown,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Add Place',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
