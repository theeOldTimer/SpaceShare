part of 'authentication_bloc.dart';

abstract class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object?> get props => [];
}

// 1. Triggered when the app starts or user status changes
class AuthenticationUserChanged extends AuthenticationEvent {
  final MyUser? user; 
  const AuthenticationUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

// 2. Added: Triggered when user clicks "Sign In"
class SignInRequired extends AuthenticationEvent {
  final String email;
  final String password;

  const SignInRequired(this.email, this.password);

  @override
  List<Object?> get props => [email, password];
}

// 3. Added: Triggered when user clicks "Sign Up"
class SignUpRequired extends AuthenticationEvent {
  final MyUser user;
  final String password;

  const SignUpRequired(this.user, this.password);

  @override
  List<Object?> get props => [user, password];
}

// 4. Added: Triggered when user clicks "Log Out"
class SignOutRequired extends AuthenticationEvent {
  const SignOutRequired();
}