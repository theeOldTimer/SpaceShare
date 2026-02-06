class Property {
  final String propertyId;
  final String ownerId;
  final String name; // This will map to 'title' in the DB
  final String description;
  final String price;
  final String imageUrl; // Adjusted from List<String> to String to match your JSON

  Property({
    required this.propertyId,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  /// FIX: Add this getter so 'property.id' works in your Repository
  String get id => propertyId;

  /// Converts the Property object into a Map for Supabase
  /// Adjusted to match your actual database column names: 'title' and 'image_url'
  Map<String, dynamic> toDocument() {
    return {
      'id': propertyId,
      'owner_id': ownerId,
      'title': name, // Database column is 'title'
      'description': description,
      'price': price,
      'image_url': imageUrl, // Database column is 'image_url'
    };
  }

  /// Creates a Property object from Supabase data
  /// Maps 'title' -> 'name' and handles the singular 'image_url'
  static Property fromDocument(Map<String, dynamic> doc) {
    return Property(
      propertyId: doc['id']?.toString() ?? '',
      ownerId: doc['owner_id'] ?? doc['host_id'] ?? '',
      name: doc['title'] ?? '', // Mapping DB 'title' to model 'name'
      description: doc['description'] ?? '',
      price: doc['price']?.toString() ?? '0',
      imageUrl: doc['image_url']?.toString() ?? '', // Mapping DB singular string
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
    String? imageUrl,
  }) {
    return Property(
      propertyId: propertyId ?? this.propertyId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}