import 'models/models.dart';

/// Abstract interface for User-related operations.
/// This allows the Bloc to remain agnostic of the backend (e.g., Supabase vs Firebase).
abstract class UserRepository {
  /// Stream that emits the current user whenever the auth state changes.
  /// Should emit [MyUser.empty] or `null` when the user is logged out.
  Stream<MyUser?> get user;

  /// Standard Email/Password registration.
  /// Returns the newly created [MyUser].
  Future<MyUser> signUp(MyUser myUser, String password);

  /// Saves or updates additional user metadata in your database (e.g., a 'profiles' table).
  Future<void> setUserData(MyUser user);

  /// Standard Email/Password login.
  Future<void> signIn(String email, String password);

  /// Fetches specific user data/profile information by ID.
  Future<MyUser> getMyUser(String userId);

  /// Triggers OAuth flow with Google.
  Future<void> signInWithGoogle();

  /// Ends the current session and signs the user out.
  Future<void> logOut();

  /// Sends a password reset email to the provided [email] address.
  Future<void> resetPassword(String email);

  /// Updates the current authenticated user's password.
  Future<void> updatePassword(String newPassword);
}
