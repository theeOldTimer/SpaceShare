import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:user_repository/user_repository.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  late final StreamSubscription<MyUser?> _userSubscription;

  AuthenticationBloc({required this.userRepository})
    : super(const AuthenticationState.unknown()) {
    // 1. Listen to the user stream from the repository
    _userSubscription = userRepository.user.listen((user) {
      add(AuthenticationUserChanged(user));
    });

    // 2. Handle User Changes (Triggered by the subscription)
    on<AuthenticationUserChanged>((event, emit) {
      if (event.user != null && event.user != MyUser.empty) {
        emit(AuthenticationState.authenticated(event.user!));
      } else {
        emit(const AuthenticationState.unauthenticated());
      }
    });

    // 3. Handle Sign In
    on<SignInRequired>((event, emit) async {
      try {
        debugPrint("Bloc: Attempting Login for ${event.email}...");
        await userRepository
            .signIn(event.email, event.password)
            .timeout(const Duration(seconds: 20));
        // Note: Success is handled by the subscription above automatically.
      } catch (e) {
        debugPrint("Bloc: Sign In Fail: $e");
        // Force unauthenticated state to trigger listeners and stop loaders
        emit(const AuthenticationState.unauthenticated());
      }
    });

    // 4. Handle Sign Up
    on<SignUpRequired>((event, emit) async {
      try {
        debugPrint("Bloc: Attempting Sign Up for ${event.user.email}...");
        await userRepository
            .signUp(event.user, event.password)
            .timeout(const Duration(seconds: 20));
        // Note: Success is handled by the subscription above.
      } catch (e) {
        debugPrint("Bloc: Sign Up Fail: $e");
        emit(const AuthenticationState.unauthenticated());
      }
    });

    // 5. Handle Google Sign In
    on<GoogleSignInRequired>((event, emit) async {
      try {
        debugPrint("Bloc: Attempting Google Sign In...");
        await userRepository.signInWithGoogle();
      } catch (e) {
        debugPrint("Bloc: Google Sign In Fail: $e");
        emit(const AuthenticationState.unauthenticated());
      }
    });

    // 6. Handle Sign Out
    on<SignOutRequired>((event, emit) async {
      try {
        debugPrint("Bloc: Attempting Sign Out...");
        await userRepository.logOut();
        // The stream will naturally emit null, triggering AuthenticationUserChanged
      } catch (e) {
        debugPrint("Bloc: Sign Out Fail: $e");
      }
    });
  }

  @override
  Future<void> close() {
    _userSubscription.cancel();
    return super.close();
  }
}
