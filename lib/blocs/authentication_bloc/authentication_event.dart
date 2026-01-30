part of 'authentication_bloc.dart';

abstract class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the user stream in the repository emits a new value.
class AuthenticationUserChanged extends AuthenticationEvent {
  final MyUser? user;

  const AuthenticationUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

/// Triggered when the user attempts to sign in with Email and Password.
class SignInRequired extends AuthenticationEvent {
  final String email;
  final String password;

  const SignInRequired(this.email, this.password);

  @override
  List<Object?> get props => [email, password];
}

/// Triggered when the user attempts to create a new account.
class SignUpRequired extends AuthenticationEvent {
  final MyUser user;
  final String password;

  const SignUpRequired(this.user, this.password);

  @override
  List<Object?> get props => [user, password];
}

/// Triggered when the user clicks "Continue with Google".
class GoogleSignInRequired extends AuthenticationEvent {
  const GoogleSignInRequired();
}

/// Triggered when the user clicks "Log Out".
class SignOutRequired extends AuthenticationEvent {
  const SignOutRequired();
}
