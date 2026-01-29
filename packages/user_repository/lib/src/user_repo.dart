import 'models/models.dart';
import 'models/booking.dart';
import 'models/property.dart';

abstract class UserRepository {
  /// Stream that emits the current user whenever the auth state or Firestore doc changes.
  Stream<MyUser?> get user;

  /// Standard Email/Password registration.
  Future<MyUser> signUp(MyUser myUser, String password);

  /// Saves or updates additional user metadata in Firestore.
  Future<void> setUserData(MyUser user);

  /// Standard Email/Password login.
  Future<void> signIn(String email, String password);

  /// Triggers Google Sign-In and authenticates with Firebase.
  Future<void> signInWithGoogle();

  /// Signs the user out of Firebase and Google.
  Future<void> logOut();

  /// Sends a password reset email via Firebase.
  Future<void> resetPassword(String email);

  /// Updates the user's password (requires recent login).
  Future<void> updatePassword(String newPassword);

  /// Creates a new booking record.
  Future<void> createBooking(Booking booking);

  /// Retrieves bookings associated with a specific user ID.
  Future<List<Booking>> getBookings(String userId);

  /// Add a new property listing.
  Future<void> createProperty(Property property);

  /// Get properties listed by a specific owner.
  Future<List<Property>> getMyProperties(String ownerId);

  /// Delete a property listing.
  Future<void> deleteProperty(String propertyId);

  /// Update property details.
  Future<void> updateProperty(Property property);
}
