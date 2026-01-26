import 'models/models.dart';
import 'models/booking.dart';
import 'models/property.dart';

abstract class UserRepository {
  /// Stream that emits the current user whenever the authentication state changes.
  Stream<MyUser?> get user;

  /// Standard Email/Password registration.
  Future<MyUser> signUp(MyUser myUser, String password);

  /// Saves or updates additional user metadata in Firestore.
  Future<void> setUserData(MyUser user);

  /// Standard Email/Password login.
  Future<void> signIn(String email, String password);

  /// Triggers the Google Sign-In flow (OAuth2) and authenticates with Firebase.
  Future<void> signInWithGoogle();

  /// Signs the user out of both Firebase and Google.
  Future<void> logOut();

  /// Sends a password reset email via Firebase.
  Future<void> resetPassword(String email);

  /// Creates a new booking record in the database.
  Future<void> createBooking(Booking booking);

  /// Retrieves a list of bookings associated with a specific user ID.
  Future<List<Booking>> getBookings(String userId);
  // Add these to your abstract class UserRepository:

/// Add a new property listing
Future<void> createProperty(Property property);

/// Get all properties listed by a specific user (the owner)
Future<List<Property>> getMyProperties(String ownerId);

/// Delete a property listing
Future<void> deleteProperty(String propertyId);

/// Update property details (Price, Description, etc.)
Future<void> updateProperty(Property property);
}
