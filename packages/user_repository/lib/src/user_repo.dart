import 'models/models.dart';
import 'models/booking.dart'; // Import it here

abstract class UserRepository {
  Stream<MyUser?> get user;
  Future<MyUser> signUp(MyUser myUser, String password);
  Future<void> setUserData(MyUser user);
  Future<void> signIn(String email, String password);
  Future<void> logOut();

  // ADD THESE TWO LINES:
  Future<void> createBooking(Booking booking);
  Future<List<Booking>> getBookings(String userId);
}
