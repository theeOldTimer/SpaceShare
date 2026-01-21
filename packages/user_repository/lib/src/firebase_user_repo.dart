import 'package:firebase_auth/firebase_auth.dart' as firebase_auth; // Alias this!
import '../user_repository.dart';

class FirebaseUserRepo implements UserRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth;

  FirebaseUserRepo({
    firebase_auth.FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  @override
  Stream<MyUser?> get user {
    return _firebaseAuth.authStateChanges().map((firebaseUser) {
      if (firebaseUser == null) {
        return MyUser.empty;
      }
      return MyUser(
        userId: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        name: '',
      );
    });
  }

  // Add these empty functions for now to stop the "missing implementation" error
  @override
  Future<void> signIn(String email, String password) async {}
  
  @override
  Future<MyUser> signUp(MyUser myUser, String password) async { return MyUser.empty; }
  
  @override
  Future<void> setUserData(MyUser user) async {}

  @override
  Future<void> logOut() async {}
}