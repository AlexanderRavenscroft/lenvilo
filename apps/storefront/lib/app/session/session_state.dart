part of 'session_cubit.dart';

@immutable
sealed class SessionState {
  const SessionState();
}

final class SessionChecking extends SessionState {
  const SessionChecking();
}

final class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}

final class SessionAuthenticated extends SessionState {
  final AuthUser user;
  final UserProfile profile;

  const SessionAuthenticated({required this.user, required this.profile});
}

final class SessionProfileFailure extends SessionState {
  final AuthUser user;
  final ProfileExceptionCode code;

  const SessionProfileFailure({required this.user, required this.code});
}

final class SessionAuthFailure extends SessionState {
  final AuthExceptionCode code;

  const SessionAuthFailure({this.code = AuthExceptionCode.unknown});
}
