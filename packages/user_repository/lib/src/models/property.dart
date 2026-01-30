class Property {
  final String propertyId;
  final String ownerId;
  final String name;
  final String description;
  final String price;
  final List<String> imageUrls;

  Property({
    required this.propertyId,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrls,
  });

  /// FIX: Add this getter so 'property.id' works in your Repository
  String get id => propertyId;

  /// Converts the Property object into a Map for Supabase
  Map<String, dynamic> toDocument() {
    return {
      'id': propertyId,
      'owner_id': ownerId,
      'name': name,
      'description': description,
      'price': price,
      'image_urls': imageUrls,
    };
  }

  /// Creates a Property object from Supabase data
  static Property fromDocument(Map<String, dynamic> doc) {
    return Property(
      propertyId: doc['id'] ?? '',
      ownerId: doc['owner_id'] ?? '',
      name: doc['name'] ?? '',
      description: doc['description'] ?? '',
      price: doc['price']?.toString() ?? '0',
      imageUrls: List<String>.from(doc['image_urls'] ?? []),
    );
  }

  /// Factory for compatibility with different parts of the app
  factory Property.fromMap(Map<String, dynamic> map) => fromDocument(map);

  /// Helper method to create a copy of the property with updated fields
  Property copyWith({
    String? propertyId,
    String? ownerId,
    String? name,
    String? description,
    String? price,
    List<String>? imageUrls,
  }) {
    return Property(
      propertyId: propertyId ?? this.propertyId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }
}
