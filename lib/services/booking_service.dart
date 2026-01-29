import 'package:cloud_firestore/cloud_firestore.dart';
// FIX 1: Use the correct project name 'spaceshare_project'
import 'package:spaceshare_project/services/mpesa_service.dart';
// FIX 2: Use the package import for user_repository instead of the relative path
import 'package:user_repository/user_repository.dart';

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Save a new booking to Firestore
  Future<void> createBooking(Booking booking) async {
    try {
      await _db
          .collection('bookings')
          .doc(booking.bookingId)
          .set(booking.toDocument());
      print("Booking saved successfully!");
    } catch (e) {
      print("Error saving booking: $e");
      rethrow;
    }
  }

  // Update booking status
  Future<void> updateBookingStatus(
    String bookingId,
    String status, {
    String? checkoutId,
  }) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': status,
      if (checkoutId != null) 'checkoutRequestId': checkoutId,
    });
  }
}
