import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../user_repository.dart';

class SupabaseUserRepo implements UserRepository {
  final _supabase = Supabase.instance.client;

  @override
  Stream<MyUser?> get user {
    return _supabase.auth.onAuthStateChange.asyncMap((data) async {
      final user = data.session?.user;

      // If no session, return empty user to trigger unauthenticated state
      if (user == null) return MyUser.empty;

      try {
        // Attempt to fetch full profile from 'profiles' table
        final profile = await getMyUser(
          user.id,
        ).timeout(const Duration(seconds: 5));

        // If the profile fetch returns empty, use the auth metadata as a safety fallback
        if (profile == MyUser.empty) {
          return MyUser(
            userId: user.id,
            email: user.email ?? '',
            name: user.userMetadata?['full_name'] ?? '',
            phoneNumber: user.userMetadata?['phone'] ?? '',
          );
        }
        return profile;
      } catch (e) {
        debugPrint("Error in user stream: $e");
        return MyUser(
          userId: user.id,
          email: user.email ?? '',
          name: user.userMetadata?['full_name'] ?? '',
          phoneNumber: user.userMetadata?['phone'] ?? '',
        );
      }
    });
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      debugPrint("SignIn Error: $e");
      rethrow;
    }
  }

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async {
    try {
      // 1. Create the Auth User
      final response = await _supabase.auth.signUp(
        email: myUser.email,
        password: password,
        data: {'full_name': myUser.name, 'phone': myUser.phoneNumber},
      );

      final user = response.user;
      if (user == null) throw Exception("Signup failed: User is null");

      // 2. Create the Database Profile
      final updatedUser = myUser.copyWith(userId: user.id);
      await setUserData(updatedUser);

      return updatedUser;
    } catch (e) {
      debugPrint("SignUp Error: $e");
      rethrow;
    }
  }

  @override
  Future<void> setUserData(MyUser user) async {
    try {
      await _supabase.from('profiles').upsert({
        'id': user.userId,
        'full_name': user.name,
        'phone': user.phoneNumber,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("setUserData Error: $e");
      rethrow;
    }
  }

  @override
  Future<MyUser> getMyUser(String userId) async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle(); // maybeSingle avoids throwing error if not found

      if (data == null) return MyUser.empty;

      return MyUser(
        userId: userId,
        email: _supabase.auth.currentUser?.email ?? '',
        name: data['full_name'] ?? '',
        phoneNumber: data['phone'] ?? '',
      );
    } catch (e) {
      debugPrint("getMyUser Error: $e");
      return MyUser.empty;
    }
  }

  @override
  Future<void> logOut() async => await _supabase.auth.signOut();

  @override
  Future<void> signInWithGoogle() async {
    // Zero Firebase traces - using Supabase native OAuth
    await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.spaceshare://login-callback',
    );
  }

  @override
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    await _supabase.auth.updateUser(UserAttributes(password: newPassword));
  }
}
