import 'package:cloud_firestore/cloud_firestore.dart';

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

  Map<String, Object?> toDocument() {
    return {
      'propertyId': propertyId,
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'type': type,
      'price': price,
      'location': location,
      'imageUrls': imageUrls,
      'isAvailable': isAvailable,
    };
  }

  static PropertyEntity fromDocument(Map<String, dynamic> doc) {
    return PropertyEntity(
      propertyId: doc['propertyId'] ?? '',
      ownerId: doc['ownerId'] ?? '',
      name: doc['name'] ?? '',
      description: doc['description'] ?? '',
      type: doc['type'] ?? '',
      price: (doc['price'] as num).toDouble(),
      location: doc['location'] ?? '',
      imageUrls: List<String>.from(doc['imageUrls'] ?? []),
      isAvailable: doc['isAvailable'] ?? true,
    );
  }
}
