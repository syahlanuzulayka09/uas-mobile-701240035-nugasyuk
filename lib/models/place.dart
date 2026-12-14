
class Place {
  final int? id;
  final String name;
  final String location;
  final String category;
  final String description;
  final String address;
  final bool isFavorite;

  // Informasi tambahan tempat
  final String imageUrl;
  final String openingHours;
  final String priceRange;
  final String facilities;
  final String contact;
  final String mapsUrl;

  Place({
    this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.description,
    required this.address,
    this.isFavorite = false,
    this.imageUrl = '',
    this.openingHours = '',
    this.priceRange = '',
    this.facilities = '',
    this.contact = '',
    this.mapsUrl = '',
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
      'imageUrl': imageUrl,
      'openingHours': openingHours,
      'priceRange': priceRange,
      'facilities': facilities,
      'contact': contact,
      'mapsUrl': mapsUrl,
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
      imageUrl: map['imageUrl'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? '',
      priceRange: map['priceRange'] as String? ?? '',
      facilities: map['facilities'] as String? ?? '',
      contact: map['contact'] as String? ?? '',
      mapsUrl: map['mapsUrl'] as String? ?? '',
    );
  }

  Place copyWith({
    int? id,
    String? name,
    String? location,
    String? category,
    String? description,
    String? address,
    bool? isFavorite,
    String? imageUrl,
    String? openingHours,
    String? priceRange,
    String? facilities,
    String? contact,
    String? mapsUrl,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      description: description ?? this.description,
      address: address ?? this.address,
      isFavorite: isFavorite ?? this.isFavorite,
      imageUrl: imageUrl ?? this.imageUrl,
      openingHours: openingHours ?? this.openingHours,
      priceRange: priceRange ?? this.priceRange,
      facilities: facilities ?? this.facilities,
      contact: contact ?? this.contact,
      mapsUrl: mapsUrl ?? this.mapsUrl,
    );
  }
}
