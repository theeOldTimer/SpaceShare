import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user_repository/user_repository.dart';

class BookingService {
  final _supabase = Supabase.instance.client;

  // 1. Save a new booking to Supabase
  Future<void> createBooking(Booking booking) async {
    try {
      await _supabase
          .from('bookings')
          .insert(
            // FIX: Changed from toMap() back to toDocument()
            // to match the method defined in your SupabaseUserRepo / Booking model
            booking.toDocument(),
          );
      print("Booking saved to Supabase successfully!");
    } catch (e) {
      print("Error saving booking: $e");
      rethrow;
    }
  }

  // 2. Update booking status
  Future<void> updateBookingStatus(
    String bookingId,
    String status, {
    String? checkoutId,
  }) async {
    try {
      await _supabase
          .from('bookings')
          .update({
            'status': status,
            if (checkoutId != null) 'checkout_request_id': checkoutId,
          })
          .eq('id', bookingId);
    } catch (e) {
      print("Error updating status: $e");
    }
  }

  // 3. REAL-TIME: Listen for payment status changes
  Stream<List<Map<String, dynamic>>> watchBookingStatus(String bookingId) {
    return _supabase
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('id', bookingId);
  }
}
