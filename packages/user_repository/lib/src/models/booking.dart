import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String bookingId;
  final String userId;
  final String userName;
  final String spaceName;
  final String price;
  final DateTime bookingDate;
  final String status;
  final String? checkoutRequestId;

  Booking({
    required this.bookingId,
    required this.userId,
    required this.userName,
    required this.spaceName,
    required this.price,
    required this.bookingDate,
    this.status = 'pending',
    this.checkoutRequestId,
  });

  Map<String, dynamic> toDocument() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'userName': userName,
      'spaceName': spaceName,
      'price': price,
      'bookingDate': bookingDate,
      'status': status,
      'checkoutRequestId': checkoutRequestId,
    };
  }

  static Booking fromDocument(Map<String, dynamic> doc) {
    return Booking(
      bookingId: doc['bookingId'] ?? '',
      userId: doc['userId'] ?? '',
      userName: doc['userName'] ?? '',
      spaceName: doc['spaceName'] ?? '',
      price: doc['price'] ?? '',
      // This line works now because of the import
      bookingDate: (doc['bookingDate'] as Timestamp).toDate(),
      status: doc['status'] ?? 'pending',
      checkoutRequestId: doc['checkoutRequestId'],
    );
  }
}
