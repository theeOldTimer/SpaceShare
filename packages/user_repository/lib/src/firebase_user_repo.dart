import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../user_repository.dart';

class FirebaseUserRepo implements UserRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Collections constants to avoid typos
  final usersCollection = FirebaseFirestore.instance.collection('users');
  final bookingsCollection = FirebaseFirestore.instance.collection('bookings');
  final propertiesCollection = FirebaseFirestore.instance.collection(
    'properties',
  );

  FirebaseUserRepo({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Stream<MyUser?> get user {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return MyUser.empty;

      try {
        final doc = await usersCollection.doc(firebaseUser.uid).get();
        if (doc.exists && doc.data() != null) {
          return MyUser.fromEntity(MyUserEntity.fromDocument(doc.data()!));
        }
      } catch (e) {
        log("Error fetching user doc: $e");
      }

      // Fallback: If Firestore doc doesn't exist yet, return user from Auth data
      return MyUser(
        userId: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? '',
        picture: firebaseUser.photoURL,
        phoneNumber: firebaseUser.phoneNumber ?? '',
      );
    });
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      log("SignIn Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      // Check if user exists in Firestore, if not, create them
      final doc = await usersCollection.doc(userCredential.user!.uid).get();
      if (!doc.exists) {
        MyUser newUser = MyUser(
          userId: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          name: userCredential.user!.displayName ?? '',
          picture: userCredential.user!.photoURL ?? '',
          phoneNumber: userCredential.user!.phoneNumber ?? '',
        );
        await setUserData(newUser);
      }
    } catch (e) {
      log("Google Sign-In Error: $e");
      rethrow;
    }
  }

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(
            email: myUser.email,
            password: password,
          );

      // Create updated user with the new Firebase UID
      MyUser updatedUser = MyUser(
        userId: userCredential.user!.uid,
        email: myUser.email,
        name: myUser.name,
        picture: myUser.picture ?? '',
        phoneNumber: myUser.phoneNumber,
      );

      await setUserData(updatedUser);
      return updatedUser;
    } catch (e) {
      log("SignUp Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> setUserData(MyUser user) async {
    try {
      await usersCollection.doc(user.userId).set(user.toEntity().toDocument());
    } catch (e) {
      log("SetUserData Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } catch (e) {
      log("Reset Password Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    try {
      await _firebaseAuth.currentUser?.updatePassword(newPassword);
    } catch (e) {
      log("Update Password Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      log("LogOut Error: $e");
    }
  }

  // --- BOOKING LOGIC ---
  @override
  Future<void> createBooking(Booking booking) async {
    try {
      await bookingsCollection.doc(booking.bookingId).set(booking.toDocument());
    } catch (e) {
      log("Booking Error: $e");
      rethrow;
    }
  }

  @override
  Future<List<Booking>> getBookings(String userId) async {
    try {
      final snapshot = await bookingsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('bookingDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Booking.fromDocument(doc.data()))
          .toList();
    } catch (e) {
      log("GetBookings Error: $e");
      return [];
    }
  }

  // --- PROPERTY LOGIC ---
  @override
  Future<void> createProperty(Property property) async {
    try {
      await propertiesCollection
          .doc(property.propertyId)
          .set(property.toDocument());
    } catch (e) {
      log("Create Property Error: $e");
      rethrow;
    }
  }

  @override
  Future<List<Property>> getMyProperties(String ownerId) async {
    try {
      final snapshot = await propertiesCollection
          .where('ownerId', isEqualTo: ownerId)
          .get();
      return snapshot.docs
          .map((doc) => Property.fromDocument(doc.data()))
          .toList();
    } catch (e) {
      log("GetMyProperties Error: $e");
      return [];
    }
  }

  @override
  Future<void> updateProperty(Property property) async {
    try {
      await propertiesCollection
          .doc(property.propertyId)
          .update(property.toDocument());
    } catch (e) {
      log("Update Property Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> deleteProperty(String propertyId) async {
    try {
      await propertiesCollection.doc(propertyId).delete();
    } catch (e) {
      log("Delete Property Error: $e");
      rethrow;
    }
  }
}
