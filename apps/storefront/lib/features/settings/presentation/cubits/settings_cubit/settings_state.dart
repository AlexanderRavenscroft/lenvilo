part of 'settings_cubit.dart';

enum SettingsStatus { initial, loading, ready, saving, failure }

@immutable
final class SettingsState {
  final UserSettings settings;
  final SettingsStatus status;
  final SettingsExceptionCode? error;

  const SettingsState({
    this.settings = const UserSettings(),
    this.status = SettingsStatus.initial,
    this.error,
  });

  bool get isBusy =>
      status == SettingsStatus.loading || status == SettingsStatus.saving;

  SettingsState copyWith({
    UserSettings? settings,
    SettingsStatus? status,
    SettingsExceptionCode? error,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      status: status ?? this.status,
      error: error,
    );
  }
}
