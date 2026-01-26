import 'package:cloud_firestore/cloud_firestore.dart';

class Property {
  final String propertyId;
  final String ownerId;
  final String name;
  final String description;
  final String type; // e.g., "Office", "Studio", "Warehouse"
  final double price;
  final String location;
  final List<String> imageUrls;
  final bool isAvailable;
  
  // Extra features for your listings
  final int views; 
  final DateTime? createdAt;

  Property({
    required this.propertyId,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.type,
    required this.price,
    required this.location,
    required this.imageUrls,
    this.isAvailable = true,
    this.views = 0,
    this.createdAt,
  });

  /// Converts the Property object into a Map for Firestore storage
  Map<String, dynamic> toDocument() {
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
      'views': views,
      'createdAt': createdAt ?? DateTime.now(),
    };
  }

  /// Creates a Property object from a Firestore Document
  static Property fromDocument(Map<String, dynamic> doc) {
    return Property(
      propertyId: doc['propertyId'] ?? '',
      ownerId: doc['ownerId'] ?? '',
      name: doc['name'] ?? '',
      description: doc['description'] ?? '',
      type: doc['type'] ?? '',
      price: (doc['price'] as num).toDouble(),
      location: doc['location'] ?? '',
      imageUrls: List<String>.from(doc['imageUrls'] ?? []),
      isAvailable: doc['isAvailable'] ?? true,
      views: doc['views'] ?? 0,
      createdAt: doc['createdAt'] != null 
          ? (doc['createdAt'] as Timestamp).toDate() 
          : null,
    );
  }
}