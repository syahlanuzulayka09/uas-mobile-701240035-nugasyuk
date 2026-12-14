
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/place_providers.dart';
import '../services/database_helper.dart';

const Color reviewBrown = Color(0xFF594536);
const Color reviewCream = Color(0xFFF5EFE6);
const Color reviewSoftBrown = Color(0xFF9B8065);

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  List<Map<String, dynamic>> reviews = [];

  final TextEditingController commentController =
      TextEditingController();

  int? selectedPlaceId;
  int selectedRating = 5;
  int? editingId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> loadReviews() async {
    final data = await DatabaseHelper.instance.getAllReviews();

    if (!mounted) return;

    setState(() {
      reviews = data;
      isLoading = false;
    });
  }

  void resetForm() {
    setState(() {
      editingId = null;
      selectedPlaceId = null;
      selectedRating = 5;
      commentController.clear();
    });
  }

  Future<void> saveReview() async {
    final comment = commentController.text.trim();

    if (selectedPlaceId == null || comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih tempat dan isi komentar terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final places = context.read<PlaceProvider>().places;

    final selectedPlace = places.firstWhere(
      (place) => place.id == selectedPlaceId,
    );

    final review = {
      'placeId': selectedPlaceId,
      'placeName': selectedPlace.name,
      'rating': selectedRating,
      'comment': comment,
      'createdAt': DateTime.now().toIso8601String(),
    };

    if (editingId == null) {
      await DatabaseHelper.instance.insertReview(review);
    } else {
      await DatabaseHelper.instance.updateReview(
        editingId!,
        review,
      );
    }

    if (!mounted) return;

    resetForm();
    await loadReviews();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ulasan berhasil disimpan!'),
      ),
    );
  }

  void editReview(Map<String, dynamic> review) {
    setState(() {
      editingId = review['id'] as int;
      selectedPlaceId = review['placeId'] as int;
      selectedRating = review['rating'] as int;
      commentController.text = review['comment'] as String;
    });
  }

  Future<void> deleteReview(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Ulasan?'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus ulasan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteReview(id);

      if (!mounted) return;

      await loadReviews();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ulasan berhasil dihapus.'),
        ),
      );
    }
  }

  Widget buildReviewForm(List<dynamic> places) {
    final availablePlaces = places
        .where((place) => place.id != null)
        .toList();

    final currentPlaceId = availablePlaces.any(
      (place) => place.id == selectedPlaceId,
    )
        ? selectedPlaceId
        : null;

    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              editingId == null ? 'Tulis Ulasan' : 'Edit Ulasan',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: reviewBrown,
              ),
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<int>(
              initialValue: currentPlaceId,
              decoration: const InputDecoration(
                labelText: 'Pilih tempat',
                border: OutlineInputBorder(),
              ),
              items: availablePlaces.map<DropdownMenuItem<int>>(
                (place) {
                  return DropdownMenuItem<int>(
                    value: place.id as int,
                    child: Text(place.name),
                  );
                },
              ).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPlaceId = value;
                });
              },
            ),

            const SizedBox(height: 14),

            const Text(
              'Rating tempat',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),

            DropdownButtonFormField<int>(
              initialValue: selectedRating,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: List.generate(5, (index) {
                final rating = index + 1;

                return DropdownMenuItem<int>(
                  value: rating,
                  child: Row(
                    children: [
                      ...List.generate(
                        rating,
                        (_) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('$rating/5'),
                    ],
                  ),
                );
              }),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedRating = value;
                  });
                }
              },
            ),

            const SizedBox(height: 14),

            TextField(
              controller: commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Komentar atau pengalaman',
                hintText:
                    'Ceritakan pengalamanmu di tempat ini...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: reviewBrown,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: availablePlaces.isEmpty
                        ? null
                        : saveReview,
                    child: Text(
                      editingId == null
                          ? 'Simpan Ulasan'
                          : 'Perbarui Ulasan',
                    ),
                  ),
                ),
                if (editingId != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: resetForm,
                    child: const Text('Batal'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildReviewCard(Map<String, dynamic> review) {
    final rating = review['rating'] as int;
    final date = DateTime.tryParse(
      review['createdAt'] as String,
    );

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              review['placeName'] as String,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: reviewBrown,
              ),
            ),
            const SizedBox(height: 6),

            Row(
              children: [
                ...List.generate(
                  5,
                  (index) => Icon(
                    index < rating
                        ? Icons.star
                        : Icons.star_border,
                    color: Colors.amber,
                    size: 19,
                  ),
                ),
                const Spacer(),
                if (date != null)
                  Text(
                    '${date.day}/${date.month}/${date.year}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            Text(review['comment'] as String),

            const Divider(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => editReview(review),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                  ),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () => deleteReview(
                    review['id'] as int,
                  ),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                  ),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: reviewCream,
      appBar: AppBar(
        backgroundColor: reviewCream,
        title: const Text(
          'My Reviews',
          style: TextStyle(
            color: reviewBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: Consumer<PlaceProvider>(
        builder: (context, provider, child) {
          if (isLoading || provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Bagikan pengalamanmu di tempat nugas favorit.',
                style: TextStyle(color: reviewSoftBrown),
              ),
              const SizedBox(height: 16),

              if (provider.places.isEmpty)
                const Text('Belum ada tempat untuk diulas.')
              else
                buildReviewForm(provider.places),

              const SizedBox(height: 24),

              Text(
                'Ulasan Saya (${reviews.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: reviewBrown,
                ),
              ),
              const SizedBox(height: 12),

              if (reviews.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada ulasan.\n'
                      'Yuk, bagikan pengalamanmu!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: reviewSoftBrown,
                      ),
                    ),
                  ),
                )
              else
                ...reviews.map(buildReviewCard),
            ],
          );
        },
      ),
    );
  }
}
