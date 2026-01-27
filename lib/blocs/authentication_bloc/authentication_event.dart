part of 'authentication_bloc.dart';

abstract class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object?> get props => [];
}

class AuthenticationUserChanged extends AuthenticationEvent {
  final MyUser? user;
  const AuthenticationUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

class SignInRequired extends AuthenticationEvent {
  final String email;
  final String password;
  const SignInRequired(this.email, this.password);

  @override
  List<Object?> get props => [email, password];
}

class SignUpRequired extends AuthenticationEvent {
  final MyUser user;
  final String password;
  const SignUpRequired(this.user, this.password);

  @override
  List<Object?> get props => [user, password];
}

// ADD THIS CLASS BELOW:
class GoogleSignInRequired extends AuthenticationEvent {
  const GoogleSignInRequired();
}

class SignOutRequired extends AuthenticationEvent {
  const SignOutRequired();
}
