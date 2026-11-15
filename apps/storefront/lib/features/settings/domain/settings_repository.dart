import 'package:storefront/features/settings/domain/user_settings.dart';

abstract interface class SettingsRepository {
  Future<UserSettings> loadSettings();

  Future<void> setTheme(UserTheme theme);

  Future<void> setLanguage(UserLanguage language);

  Future<void> setAutoplayBanners(bool enabled);
}
