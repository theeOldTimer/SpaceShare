part of 'authentication_bloc.dart';

enum AuthenticationStatus { authenticated, unauthenticated, unknown }

class AuthenticationState extends Equatable {
  final AuthenticationStatus status;
  final MyUser? user; // CHANGED: Must be MyUser? (from your package)

  const AuthenticationState._({
    this.status = AuthenticationStatus.unknown,
    this.user,
  });

  // State when we don't know if the user is logged in yet
  const AuthenticationState.unknown() : this._();

  // State when the user is successfully logged in
  const AuthenticationState.authenticated(MyUser user) // CHANGED: Use MyUser
      : this._(status: AuthenticationStatus.authenticated, user: user);

  // State when the user is logged out
  const AuthenticationState.unauthenticated()
      : this._(status: AuthenticationStatus.unauthenticated);

  @override
  List<Object?> get props => [status, user];
}