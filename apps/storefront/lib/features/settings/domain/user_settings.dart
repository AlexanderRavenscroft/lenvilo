enum UserTheme { light, dark, system }

enum UserLanguage { english, polish }

class UserSettings {
  final UserTheme theme;
  final UserLanguage language;

  const UserSettings({
    this.theme = UserTheme.system,
    this.language = UserLanguage.english,
  });

  UserSettings copyWith({UserTheme? theme, UserLanguage? language}) {
    return UserSettings(
      theme: theme ?? this.theme,
      language: language ?? this.language,
    );
  }
}
