import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/features/settings/domain/settings_exception.dart';
import 'package:storefront/features/settings/domain/settings_repository.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';
import 'package:storefront/features/settings/presentation/cubits/settings/settings_cubit.dart';

void main() {
  late _FakeSettingsRepository repository;
  const persisted = UserSettings(
    theme: UserTheme.dark,
    language: UserLanguage.polish,
    autoplayBanners: false,
  );

  setUp(() {
    repository = _FakeSettingsRepository(Future.value(persisted));
  });

  SettingsCubit createCubit() {
    final cubit = SettingsCubit(settingsRepository: repository);
    addTearDown(cubit.close);
    return cubit;
  }

  Future<SettingsCubit> loadCubit() async {
    final cubit = createCubit();
    await cubit.stream.firstWhere((state) => state is SettingsReady);
    return cubit;
  }

  group('SettingsCubit', () {
    test('exposes stored preferences when the initial load resolves', () async {
      final response = Completer<UserSettings>();
      repository.initialSettings = response.future;

      final cubit = createCubit();
      expect(cubit.state, isA<SettingsLoading>());
      final ready = cubit.stream.firstWhere((state) => state is SettingsReady);
      response.complete(persisted);

      expect((await ready).settings, same(persisted));
    });

    test(
      'keeps the current theme visible until the new theme is saved',
      () async {
        final cubit = await loadCubit();
        final response = Completer<void>();
        repository.onSetTheme = () => response.future;

        final pending = cubit.setTheme(UserTheme.light);
        expect(cubit.state, isA<SettingsSaving>());
        expect(cubit.state.settings.theme, UserTheme.dark);
        response.complete();
        await pending;

        expect(repository.themes, [UserTheme.light]);
        expect(cubit.state.settings.theme, UserTheme.light);
        expect(cubit.state.settings.language, UserLanguage.polish);
        expect(cubit.state.settings.autoplayBanners, isFalse);
      },
    );

    test(
      'persists language changes and preserves the other preferences',
      () async {
        final cubit = await loadCubit();

        await cubit.setLanguage(UserLanguage.spanish);

        expect(repository.languages, [UserLanguage.spanish]);
        expect(cubit.state.settings.language, UserLanguage.spanish);
        expect(cubit.state.settings.theme, UserTheme.dark);
        expect(cubit.state.settings.autoplayBanners, isFalse);
      },
    );

    test('persists an explicit switch to disabled autoplay', () async {
      repository.initialSettings = Future.value(const UserSettings());
      final cubit = await loadCubit();

      await cubit.setAutoplayBanners(false);

      expect(repository.autoplayValues, [false]);
      expect(cubit.state.settings.autoplayBanners, isFalse);
    });

    test('skips unchanged preferences and blocks concurrent writes', () async {
      final cubit = await loadCubit();
      final response = Completer<void>();
      repository.onSetTheme = () => response.future;

      await cubit.setLanguage(UserLanguage.polish);
      final pending = cubit.setTheme(UserTheme.light);
      await cubit.setLanguage(UserLanguage.spanish);
      response.complete();
      await pending;

      expect(repository.themes, [UserTheme.light]);
      expect(repository.languages, isEmpty);
      expect(cubit.state.settings.language, UserLanguage.polish);
    });

    test(
      'keeps persisted settings after a failed write and accepts a retry',
      () async {
        final cubit = await loadCubit();
        repository.onSetTheme = () async => throw const SettingsException(
          SettingsExceptionCode.persistenceFailed,
        );

        await cubit.setTheme(UserTheme.light);

        expect(
          cubit.state,
          isA<SettingsFailure>()
              .having(
                (state) => state.code,
                'code',
                SettingsExceptionCode.persistenceFailed,
              )
              .having((state) => state.settings, 'settings', same(persisted)),
        );
        repository.onSetTheme = null;
        await cubit.setTheme(UserTheme.light);

        expect(repository.themes, [UserTheme.light, UserTheme.light]);
        expect(cubit.state, isA<SettingsReady>());
        expect(cubit.state.settings.theme, UserTheme.light);
      },
    );
  });
}

class _FakeSettingsRepository implements SettingsRepository {
  Future<UserSettings> initialSettings;
  final themes = <UserTheme>[];
  final languages = <UserLanguage>[];
  final autoplayValues = <bool>[];
  Future<void> Function()? onSetTheme;

  _FakeSettingsRepository(this.initialSettings);

  @override
  Future<UserSettings> loadSettings() => initialSettings;

  @override
  Future<void> setTheme(UserTheme theme) async {
    themes.add(theme);
    await onSetTheme?.call();
  }

  @override
  Future<void> setLanguage(UserLanguage language) async {
    languages.add(language);
  }

  @override
  Future<void> setAutoplayBanners(bool enabled) async {
    autoplayValues.add(enabled);
  }
}
