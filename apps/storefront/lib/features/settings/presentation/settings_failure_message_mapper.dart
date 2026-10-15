import 'package:storefront/features/settings/domain/settings_exception.dart';

abstract final class SettingsFailureMessageMapper {
  static String forSave(SettingsExceptionCode code) {
    return switch (code) {
      SettingsExceptionCode.persistenceFailed =>
        'Could not save settings on this device. Try again.',
      SettingsExceptionCode.unknown => 'Could not update settings. Try again.',
    };
  }
}
