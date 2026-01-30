part of 'authentication_bloc.dart';

enum AuthenticationStatus { authenticated, unauthenticated, unknown }

class AuthenticationState extends Equatable {
  final AuthenticationStatus status;
  final MyUser? user;

  const AuthenticationState._({
    this.status = AuthenticationStatus.unknown,
    this.user,
  });

  /// The initial state while the app checks for an existing Supabase session
  const AuthenticationState.unknown() : this._();

  /// State used when Supabase confirms a valid user and profile exist
  const AuthenticationState.authenticated(MyUser user)
    : this._(status: AuthenticationStatus.authenticated, user: user);

  /// State used when there is no active session or the user has logged out
  const AuthenticationState.unauthenticated()
    : this._(status: AuthenticationStatus.unauthenticated);

  // --- Helper Getters ---

  bool get isAuthenticated => status == AuthenticationStatus.authenticated;
  bool get isUnauthenticated => status == AuthenticationStatus.unauthenticated;
  bool get isUnknown => status == AuthenticationStatus.unknown;

  @override
  List<Object?> get props => [status, user];
}
