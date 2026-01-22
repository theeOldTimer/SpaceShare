part of 'authentication_bloc.dart';

abstract class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered automatically when the Firebase Auth session changes
class AuthenticationUserChanged extends AuthenticationEvent {
  final MyUser? user; 
  const AuthenticationUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

/// Triggered when the user clicks the "Sign In" button
class SignInRequired extends AuthenticationEvent {
  final String email;
  final String password;

  const SignInRequired(this.email, this.password);

  @override
  List<Object?> get props => [email, password];
}

/// Triggered when the user clicks the "Create Account" button
class SignUpRequired extends AuthenticationEvent {
  final MyUser user;
  final String password;

  const SignUpRequired(this.user, this.password);

  @override
  List<Object?> get props => [user, password];
}

/// Triggered when the user clicks the "Log Out" button
class SignOutRequired extends AuthenticationEvent {
  const SignOutRequired();
}