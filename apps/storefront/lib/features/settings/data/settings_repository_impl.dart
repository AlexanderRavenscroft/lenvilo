import 'package:shared_preferences/shared_preferences.dart';
import 'package:storefront/features/settings/domain/settings_exception.dart';
import 'package:storefront/features/settings/domain/settings_repository.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepositoryImpl(this._prefs);

  @override
  Future<UserSettings> loadSettings() async {
    final theme = _prefs.getString('theme');
    final language = _prefs.getString('language');

    const defaults = UserSettings();

    return UserSettings(
      theme: UserTheme.values.firstWhere(
        (value) => value.name == theme,
        orElse: () => defaults.theme,
      ),
      language: UserLanguage.values.firstWhere(
        (value) => value.name == language,
        orElse: () => defaults.language,
      ),
    );
  }

  @override
  Future<UserSettings> setTheme(UserSettings settings, UserTheme theme) async {
    if (!await _prefs.setString('theme', theme.name)) {
      throw const SettingsException(SettingsExceptionCode.persistenceFailed);
    }
    return settings.copyWith(theme: theme);
  }

  @override
  Future<UserSettings> setLanguage(
    UserSettings settings,
    UserLanguage language,
  ) async {
    if (!await _prefs.setString('language', language.name)) {
      throw const SettingsException(SettingsExceptionCode.persistenceFailed);
    }
    return settings.copyWith(language: language);
  }
}
