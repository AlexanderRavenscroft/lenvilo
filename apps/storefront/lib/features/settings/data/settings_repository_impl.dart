import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storefront/features/settings/domain/settings_exception.dart';
import 'package:storefront/features/settings/domain/settings_repository.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  static const _themeKey = 'theme';
  static const _languageKey = 'language';
  static const _autoplayBannersKey = 'autoplay_banners';

  final SharedPreferences _prefs;

  SettingsRepositoryImpl(this._prefs);

  @override
  Future<UserSettings> loadSettings() async {
    final theme = _prefs.getString(_themeKey);
    final language = _prefs.getString(_languageKey);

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
      autoplayBanners:
          _prefs.getBool(_autoplayBannersKey) ?? defaults.autoplayBanners,
    );
  }

  @override
  Future<void> setTheme(UserTheme theme) =>
      _write(_themeKey, () => _prefs.setString(_themeKey, theme.name));

  @override
  Future<void> setLanguage(UserLanguage language) =>
      _write(_languageKey, () => _prefs.setString(_languageKey, language.name));

  @override
  Future<void> setAutoplayBanners(bool enabled) => _write(
    _autoplayBannersKey,
    () => _prefs.setBool(_autoplayBannersKey, enabled),
  );

  Future<void> _write(String key, Future<bool> Function() operation) async {
    try {
      if (!await operation()) {
        throw const SettingsException(SettingsExceptionCode.persistenceFailed);
      }
    } on PlatformException catch (exception, stackTrace) {
      log.e(
        'Could not persist setting: $key',
        error: exception,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(
        const SettingsException(SettingsExceptionCode.persistenceFailed),
        stackTrace,
      );
    }
  }
}
