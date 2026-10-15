import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/settings/domain/settings_exception.dart';
import 'package:storefront/features/settings/domain/settings_repository.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _settingsRepository;

  SettingsCubit({required this._settingsRepository})
    : super(const SettingsState());

  Future<void> loadSettings() async {
    if (state.isBusy) return;
    emit(state.copyWith(status: SettingsStatus.loading));
    await _complete(_settingsRepository.loadSettings);
  }

  Future<void> setTheme(UserTheme theme) async {
    if (state.isBusy || state.settings.theme == theme) return;
    emit(state.copyWith(status: SettingsStatus.saving));
    await _complete(() => _settingsRepository.setTheme(state.settings, theme));
  }

  Future<void> setLanguage(UserLanguage language) async {
    if (state.isBusy || state.settings.language == language) return;
    emit(state.copyWith(status: SettingsStatus.saving));
    await _complete(
      () => _settingsRepository.setLanguage(state.settings, language),
    );
  }

  Future<void> _complete(Future<UserSettings> Function() operation) async {
    try {
      final settings = await operation();
      if (isClosed) return;
      emit(state.copyWith(settings: settings, status: SettingsStatus.ready));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          error: error is SettingsException
              ? error.code
              : SettingsExceptionCode.unknown,
        ),
      );
    }
  }
}
