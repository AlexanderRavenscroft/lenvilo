import 'package:storefront/features/settings/domain/settings_exception.dart';
import 'package:storefront/l10n/app_localizations.dart';

abstract final class SettingsFailureMessageMapper {
  static String forSave(AppLocalizations l10n, SettingsExceptionCode code) {
    return switch (code) {
      SettingsExceptionCode.persistenceFailed => l10n.settingsSaveFailed,
      SettingsExceptionCode.unknown => l10n.settingsUpdateFailed,
    };
  }
}
