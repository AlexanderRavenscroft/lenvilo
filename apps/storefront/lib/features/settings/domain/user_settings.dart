enum UserTheme { light, dark, system }

enum UserLanguage {
  english('en'),
  polish('pl'),
  spanish('es');

  final String languageCode;

  const UserLanguage(this.languageCode);
}

class UserSettings {
  final UserTheme theme;
  final UserLanguage language;
  final bool autoplayBanners;

  const UserSettings({
    this.theme = UserTheme.system,
    this.language = UserLanguage.english,
    this.autoplayBanners = true,
  });

  UserSettings copyWith({
    UserTheme? theme,
    UserLanguage? language,
    bool? autoplayBanners,
  }) {
    return UserSettings(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      autoplayBanners: autoplayBanners ?? this.autoplayBanners,
    );
  }
}
