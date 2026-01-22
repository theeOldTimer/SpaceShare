import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../user_repository.dart';

class FirebaseUserRepo implements UserRepository {
  final FirebaseAuth _firebaseAuth;
  final usersCollection = FirebaseFirestore.instance.collection('users');
  final bookingsCollection = FirebaseFirestore.instance.collection('bookings');

  FirebaseUserRepo({
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Stream<MyUser?> get user {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        return MyUser.empty;
      }
      try {
        final doc = await usersCollection.doc(firebaseUser.uid).get();
        if (doc.exists && doc.data() != null) {
          return MyUser.fromEntity(MyUserEntity.fromDocument(doc.data()!));
        }
      } catch (e) {
        log("Error fetching user log: $e");
      }
      return MyUser(userId: firebaseUser.uid, email: firebaseUser.email ?? '', name: '');
    });
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async {
    try {
      UserCredential user = await _firebaseAuth.createUserWithEmailAndPassword(
        email: myUser.email,
        password: password,
      );

      myUser = MyUser(
        userId: user.user!.uid,
        email: myUser.email,
        name: myUser.name,
      );

      await setUserData(myUser);
      return myUser;
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> setUserData(MyUser user) async {
    try {
      await usersCollection.doc(user.userId).set(user.toEntity().toDocument());
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> createBooking(Booking booking) async {
    try {
      await bookingsCollection
          .doc(booking.bookingId)
          .set(booking.toDocument());
      log("Booking Log created: ${booking.bookingId}");
    } catch (e) {
      log("Booking Error: $e");
      rethrow;
    }
  }

  // FIXED: Added getBookings to retrieve logs for a specific user
  @override
  Future<List<Booking>> getBookings(String userId) async {
    try {
      // We filter by 'userId' to ensure users only see their own logs
      final snapshot = await bookingsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('bookingDate', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Booking(
          bookingId: data['bookingId'] ?? '',
          userId: data['userId'] ?? '',
          userName: data['userName'] ?? '',
          spaceName: data['spaceName'] ?? '',
          price: data['price'] ?? '',
          // Firestore stores dates as Timestamps, so we convert to DateTime
          bookingDate: (data['bookingDate'] as Timestamp).toDate(),
        );
      }).toList();
    } catch (e) {
      log("Error fetching bookings: $e");
      return []; // Return empty list on error to prevent UI crash
    }
  }

  @override
  Future<void> logOut() async {
    await _firebaseAuth.signOut();
  }
}