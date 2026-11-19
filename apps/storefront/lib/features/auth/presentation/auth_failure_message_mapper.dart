import 'package:storefront/features/auth/domain/auth_exception.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class AuthFailureMessageMapper {
  static String forSocialSignIn(AppLocalizations l10n, AuthExceptionCode code) {
    return switch (code) {
      AuthExceptionCode.emailNotConfirmed => l10n.confirmEmailBeforeSignIn,
      AuthExceptionCode.userDisabled => l10n.accountDisabled,
      AuthExceptionCode.tooManyRequests => l10n.tooManySignInAttempts,
      AuthExceptionCode.network => l10n.signInNetworkError,
      AuthExceptionCode.operationNotAllowed => l10n.signInProviderUnavailable,
      AuthExceptionCode.unknown => l10n.signInFailed,
    };
  }
}
