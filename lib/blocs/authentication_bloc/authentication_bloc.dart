import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:user_repository/user_repository.dart'; 

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  late final StreamSubscription<MyUser?> _userSubscription;

  AuthenticationBloc({required this.userRepository})
      : super(const AuthenticationState.unknown()) {
    
    // 1. LISTEN: This monitors if a user logs in or out in the background
    _userSubscription = userRepository.user.listen((user) {
      add(AuthenticationUserChanged(user));
    });

    // 2. STATUS CHANGED: Updates the UI when the user's status changes
    on<AuthenticationUserChanged>((event, emit) {
      if (event.user != MyUser.empty && event.user != null) {
        emit(AuthenticationState.authenticated(event.user!));
      } else {
        emit(const AuthenticationState.unauthenticated());
      }
    });

    // 3. SIGN IN: Tells the repository to log the user in onchange is an asyn function
    on<SignInRequired>((event, emit) async {
      try {
        await userRepository.signIn(event.email, event.password);
      } catch (e) {
        // You could emit a failure state here if you wanted to show an error
        print(e.toString());
      }
    });

    // 4. SIGN UP: Tells the repository to create a new user
    on<SignUpRequired>((event, emit) async {
      try {
        // We take the user model and password and send it to Firebase via the Repository
        await userRepository.signUp(event.user, event.password);
      } catch (e) {
        print(e.toString());
      }
    });

    // 5. SIGN OUT: Tells the repository to clear the session
    on<SignOutRequired>((event, emit) async {
      await userRepository.logOut();
    });
  }

  @override
  Future<void> close() {
    _userSubscription.cancel();
    return super.close();
  }
}