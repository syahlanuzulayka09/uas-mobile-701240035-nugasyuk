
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

  // Konfirmasi logout pengelola.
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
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
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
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

  // Konfirmasi hapus tempat.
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && place.id != null && context.mounted) {
      await context.read<PlaceProvider>().deletePlace(place.id!);
    }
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
                  leading: const CircleAvatar(
                    backgroundColor: manageCream,
                    child: Icon(
                      Icons.place_outlined,
                      color: manageBrown,
                    ),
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
                            builder: (_) => PlaceFormScreen(
                              place: place,
                            ),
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

  bool _isSaving = false;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.place?.name ?? '',
    );
    _locationController = TextEditingController(
      text: widget.place?.location ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.place?.category ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.place?.description ?? '',
    );
    _addressController = TextEditingController(
      text: widget.place?.address ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validateField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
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
    );

    final provider = context.read<PlaceProvider>();

    if (_isEditing) {
      await provider.updatePlace(place);
    } else {
      await provider.addPlace(place);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    Navigator.pop(context);
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: _validateField,
        decoration: InputDecoration(
          labelText: label,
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
              const Text(
                'Place Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: manageBrown,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lengkapi informasi tempat belajar berikut.',
                style: TextStyle(color: manageSoftBrown),
              ),
              const SizedBox(height: 24),

              _buildTextField(
                label: 'Place Name',
                controller: _nameController,
              ),
              _buildTextField(
                label: 'Location',
                controller: _locationController,
              ),
              _buildTextField(
                label: 'Category (Cafe, Library, Coworking)',
                controller: _categoryController,
              ),
              _buildTextField(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 4,
              ),
              _buildTextField(
                label: 'Full Address',
                controller: _addressController,
                maxLines: 2,
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _savePlace,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: manageBrown,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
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
