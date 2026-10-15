import 'package:storefront/features/settings/domain/user_settings.dart';

abstract interface class SettingsRepository {
  Future<UserSettings> loadSettings();

  Future<UserSettings> setTheme(UserSettings settings, UserTheme theme);

  Future<UserSettings> setLanguage(
    UserSettings settings,
    UserLanguage language,
  );
}
