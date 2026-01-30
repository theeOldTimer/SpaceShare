class PropertyEntity {
  final String propertyId;
  final String ownerId;
  final String name;
  final String description;
  final String type;
  final double price;
  final String location;
  final List<String> imageUrls;
  final bool isAvailable;

  PropertyEntity({
    required this.propertyId,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.type,
    required this.price,
    required this.location,
    required this.imageUrls,
    required this.isAvailable,
  });

  /// Convert Entity to Map for Supabase
  Map<String, dynamic> toMap() {
    return {
      'id': propertyId,
      'host_id': ownerId,
      'title': name,
      'description': description,
      'property_type': type,
      'price_per_night': price,
      'location': location,
      'image_urls': imageUrls,
      'is_available': isAvailable,
    };
  }

  /// Convert Supabase Map to Entity
  static PropertyEntity fromMap(Map<String, dynamic> map) {
    return PropertyEntity(
      propertyId: map['id']?.toString() ?? '',
      ownerId: map['host_id'] ?? '',
      name: map['title'] ?? '',
      description: map['description'] ?? '',
      type: map['property_type'] ?? '',
      price: (map['price_per_night'] as num?)?.toDouble() ?? 0.0,
      location: map['location'] ?? '',
      imageUrls: List<String>.from(map['image_urls'] ?? []),
      isAvailable: map['is_available'] ?? true,
    );
  }
}
