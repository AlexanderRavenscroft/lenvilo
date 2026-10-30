part of 'settings_cubit.dart';

@immutable
sealed class SettingsState {
  final UserSettings settings;

  const SettingsState({required this.settings});

  bool get isBusy => this is SettingsLoading || this is SettingsSaving;
}

final class SettingsLoading extends SettingsState {
  const SettingsLoading({super.settings = const UserSettings()});
}

final class SettingsReady extends SettingsState {
  const SettingsReady({required super.settings});
}

final class SettingsSaving extends SettingsState {
  const SettingsSaving({required super.settings});
}

final class SettingsFailure extends SettingsState {
  final SettingsExceptionCode code;

  const SettingsFailure(this.code, {required super.settings});
}
