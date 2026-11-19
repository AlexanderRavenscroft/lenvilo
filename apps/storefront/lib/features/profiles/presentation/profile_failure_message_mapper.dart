import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class ProfileFailureMessageMapper {
  static String forAddressLoad(
    AppLocalizations l10n,
    ProfileExceptionCode code,
  ) => _addressMessage(l10n, code) ?? l10n.addressLoadFailed;

  static String forAddressSave(
    AppLocalizations l10n,
    ProfileExceptionCode code,
  ) => _addressMessage(l10n, code) ?? l10n.addressSaveFailed;

  static String forAddressDelete(
    AppLocalizations l10n,
    ProfileExceptionCode code,
  ) => _addressMessage(l10n, code) ?? l10n.addressDeleteFailed;

  static String? _addressMessage(
    AppLocalizations l10n,
    ProfileExceptionCode code,
  ) => switch (code) {
    ProfileExceptionCode.notFound => l10n.addressNotFound,
    ProfileExceptionCode.permissionDenied => l10n.addressAccessDenied,
    _ => _sharedMessage(l10n, code),
  };

  static String forLoad(AppLocalizations l10n, ProfileExceptionCode code) {
    return _sharedMessage(l10n, code) ?? l10n.profileLoadFailed;
  }

  static String forSave(AppLocalizations l10n, ProfileExceptionCode code) {
    return _sharedMessage(l10n, code) ?? l10n.profileSaveFailed;
  }

  static String? _sharedMessage(
    AppLocalizations l10n,
    ProfileExceptionCode code,
  ) {
    return switch (code) {
      ProfileExceptionCode.network => l10n.networkErrorRetry,
      ProfileExceptionCode.unauthenticated => l10n.signInAgain,
      ProfileExceptionCode.permissionDenied => l10n.profileAccessDenied,
      ProfileExceptionCode.notFound => l10n.profileNotFound,
      ProfileExceptionCode.invalidFullName => l10n.enterFullNameError,
      ProfileExceptionCode.invalidAddress => l10n.invalidAddress,
      ProfileExceptionCode.unknown => null,
    };
  }
}
