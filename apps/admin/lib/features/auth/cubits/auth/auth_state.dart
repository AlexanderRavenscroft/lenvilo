part of 'auth_cubit.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

final class AuthChecking extends AuthState {
  const AuthChecking();
}

final class AuthCheckFailed extends AuthState {
  const AuthCheckFailed();
}

final class AuthAccessDenied extends AuthState {
  const AuthAccessDenied();
}

final class AuthAuthorized extends AuthState {
  final User user;

  const AuthAuthorized(this.user);
}
