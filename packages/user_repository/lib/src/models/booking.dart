import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String bookingId;
  final String userId;
  final String userName;
  final String spaceName;
  final String price;
  final DateTime bookingDate;

  Booking({
    required this.bookingId,
    required this.userId,
    required this.userName,
    required this.spaceName,
    required this.price,
    required this.bookingDate,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toDocument() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'userName': userName,
      'spaceName': spaceName,
      'price': price,
      'bookingDate': bookingDate,
    };
  }

  // Create Booking object from Firestore document
  static Booking fromDocument(Map<String, dynamic> doc) {
    return Booking(
      bookingId: doc['bookingId'] ?? '',
      userId: doc['userId'] ?? '',
      userName: doc['userName'] ?? '',
      spaceName: doc['spaceName'] ?? '',
      price: doc['price'] ?? '',
      bookingDate: (doc['bookingDate'] as Timestamp).toDate(),
    );
  }
}