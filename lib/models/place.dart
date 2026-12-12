
class Place {
  final int? id;
  final String name;
  final String location;
  final String category;
  final String description;
  final String address;
  final bool isFavorite;

  Place({
    this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.description,
    required this.address,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'category': category,
      'description': description,
      'address': address,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  factory Place.fromMap(Map<String, dynamic> map) {
    return Place(
      id: map['id'] as int?,
      name: map['name'] as String,
      location: map['location'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      address: map['address'] as String,
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
    );
  }

  // Membuat salinan data dengan perubahan tertentu
  Place copyWith({
    int? id,
    String? name,
    String? location,
    String? category,
    String? description,
    String? address,
    bool? isFavorite,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      description: description ?? this.description,
      address: address ?? this.address,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
