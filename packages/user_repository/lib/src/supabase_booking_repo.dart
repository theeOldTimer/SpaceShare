import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// FIX Line 2: Using the direct path to the model as seen in your previous repository structure
import 'package:user_repository/src/models/booking.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 

class SupabaseBookingRepo {
  // FIX Line 6: Reference the client directly
  final SupabaseClient _supabase = Supabase.instance.client;

  /// 1. Create a new booking
  /// This will now include the checkout_request_id thanks to our model update
  Future<void> createBooking(Booking booking) async {
    try {
      final bookingData = booking.toDocument();
      await _supabase.from('bookings').insert(bookingData);
    } catch (e) {
      debugPrint("Error creating booking: $e");
      rethrow;
    }
  }

  /// 2. Fetch bookings for a specific Guest (User)
  Future<List<Booking>> getMyBookings(String userId) async {
    try {
      final data = await _supabase
          .from('bookings')
          .select()
          .eq('user_id', userId)
          .order('id', ascending: false); 

      return (data as List).map((json) => Booking.fromDocument(json)).toList();
    } catch (e) {
      debugPrint("Error fetching user bookings: $e");
      return [];
    }
  }

  /// 3. Update booking status
  /// Useful for manual overrides or internal app logic
  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _supabase
          .from('bookings')
          .update({'status': status})
          .eq('id', bookingId);
    } catch (e) {
      debugPrint("Error updating booking status: $e");
      rethrow;
    }
  }

  /// 4. Stream real-time booking updates
  /// This is the "magic" that makes the UI update instantly when 
  /// the M-Pesa Edge Function updates the database status.
  Stream<List<Booking>> watchBookings(String userId) {
    return _supabase
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((data) => data.map((json) => Booking.fromDocument(json)).toList());
  }
}