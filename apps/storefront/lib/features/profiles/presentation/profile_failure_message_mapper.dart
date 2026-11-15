import 'package:storefront/features/profiles/domain/profile_exception.dart';

abstract final class ProfileFailureMessageMapper {
  static String forAddressLoad(ProfileExceptionCode code) =>
      _addressMessage(code) ??
      'Could not load your addresses. Please try again.';

  static String forAddressSave(ProfileExceptionCode code) =>
      _addressMessage(code) ?? 'Could not save your address. Please try again.';

  static String forAddressDelete(ProfileExceptionCode code) =>
      _addressMessage(code) ??
      'Could not remove your address. Please try again.';

  static String? _addressMessage(ProfileExceptionCode code) => switch (code) {
    ProfileExceptionCode.notFound => 'This address no longer exists.',
    ProfileExceptionCode.permissionDenied =>
      'You do not have permission to access this address.',
    _ => _sharedMessage(code),
  };

  static String forLoad(ProfileExceptionCode code) {
    return _sharedMessage(code) ??
        'Could not load your profile. Please try again.';
  }

  static String forSave(ProfileExceptionCode code) {
    return _sharedMessage(code) ??
        'Could not save your profile. Please try again.';
  }

  static String? _sharedMessage(ProfileExceptionCode code) {
    return switch (code) {
      ProfileExceptionCode.network =>
        'Check your internet connection and try again.',
      ProfileExceptionCode.unauthenticated => 'Please sign in again.',
      ProfileExceptionCode.permissionDenied =>
        'You do not have permission to access this profile.',
      ProfileExceptionCode.notFound => 'Your profile could not be found.',
      ProfileExceptionCode.invalidFullName => 'Enter your full name.',
      ProfileExceptionCode.invalidAddress =>
        'Check the required fields and two-letter country code.',
      ProfileExceptionCode.unknown => null,
    };
  }
}
