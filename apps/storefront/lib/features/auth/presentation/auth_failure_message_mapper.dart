import 'package:storefront/features/auth/domain/auth_exception.dart';

abstract final class AuthFailureMessageMapper {
  static String forSocialSignIn(AuthExceptionCode code) {
    return switch (code) {
      AuthExceptionCode.emailNotConfirmed =>
        'Please confirm your email before signing in.',
      AuthExceptionCode.userDisabled => 'This account has been disabled.',
      AuthExceptionCode.tooManyRequests =>
        'Too many attempts. Try again later.',
      AuthExceptionCode.network => 'Check your internet connection.',
      AuthExceptionCode.operationNotAllowed =>
        'This sign-in provider is currently unavailable.',
      AuthExceptionCode.unknown => 'Could not sign in. Try again.',
    };
  }
}
