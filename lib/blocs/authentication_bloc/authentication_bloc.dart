import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:user_repository/user_repository.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  late final StreamSubscription<MyUser?> _userSubscription;

  AuthenticationBloc({required this.userRepository})
    : super(const AuthenticationState.unknown()) {
    _userSubscription = userRepository.user.listen((user) {
      add(AuthenticationUserChanged(user));
    });

    on<AuthenticationUserChanged>((event, emit) {
      if (event.user != MyUser.empty && event.user != null) {
        emit(AuthenticationState.authenticated(event.user!));
      } else {
        emit(const AuthenticationState.unauthenticated());
      }
    });

    on<SignInRequired>((event, emit) async {
      try {
        await userRepository.signIn(event.email, event.password);
      } catch (e) {
        print("Sign In Error: ${e.toString()}");
        emit(const AuthenticationState.unauthenticated());
      } finally {
        // Force UI update to stop spinner
        emit(state);
      }
    });

    on<SignUpRequired>((event, emit) async {
      try {
        await userRepository.signUp(event.user, event.password);
      } catch (e) {
        print("Sign Up Error: ${e.toString()}");
        emit(const AuthenticationState.unauthenticated());
      } finally {
        // CRITICAL: This was missing. It stops the spinner on the Sign Up screen.
        emit(state);
      }
    });

    on<GoogleSignInRequired>((event, emit) async {
      try {
        await userRepository.signInWithGoogle();
      } catch (e) {
        print("Google Sign In Error: ${e.toString()}");
        emit(const AuthenticationState.unauthenticated());
      } finally {
        emit(state);
      }
    });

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
