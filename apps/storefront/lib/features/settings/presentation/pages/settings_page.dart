import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';
import 'package:storefront/features/settings/presentation/cubits/settings/settings_cubit.dart';
import 'package:storefront/features/settings/presentation/settings_failure_message_mapper.dart';
import 'package:storefront/features/settings/presentation/widgets/settings_selection_sheet.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is SettingsFailure) {
          AppSnackBar.showSnackBar(
            context,
            SettingsFailureMessageMapper.forSave(
              AppLocalizations.of(context),
              state.code,
            ),
            type: SnackBarType.error,
          );
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).appSettings)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppTile(
                title: AppLocalizations.of(context).themeLabel,
                subtitle: _themeLabel(
                  state.settings.theme,
                  AppLocalizations.of(context),
                ),
                icon: _themeIcon(state.settings.theme),
                onPressed: state.isBusy
                    ? null
                    : () => _selectTheme(context, state.settings.theme),
              ),
              const Gap(AppSpacing.lg),
              AppTile(
                title: AppLocalizations.of(context).languageLabel,
                subtitle: state.settings.language.nativeName(
                  AppLocalizations.of(context),
                ),
                icon: AppIcons.language,
                onPressed: state.isBusy
                    ? null
                    : () => _selectLanguage(context, state.settings.language),
              ),
              const Gap(AppSpacing.lg),
              AppTile(
                title: AppLocalizations.of(context).autoplayBanners,
                subtitle: AppLocalizations.of(context)
                    .autoplayBannersDescription,
                icon: AppIcons.autoplay,
                onPressed: state.isBusy
                    ? null
                    : () => context.read<SettingsCubit>().setAutoplayBanners(
                        !state.settings.autoplayBanners,
                      ),
                trailing: Switch.adaptive(
                  value: state.settings.autoplayBanners,
                  onChanged: state.isBusy
                      ? null
                      : (enabled) => context
                            .read<SettingsCubit>()
                            .setAutoplayBanners(enabled),
                ),
              ),
              const Gap(AppSpacing.lg),
              AppTile(
                title: AppLocalizations.of(context).aboutLenvilo,
                subtitle: AppLocalizations.of(context).aboutLenviloSubtitle,
                icon: AppIcons.info,
                onPressed: () => _showAbout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectTheme(
    BuildContext context,
    UserTheme selectedTheme,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = await SettingsSelectionSheet.show<UserTheme>(
      context,
      title: AppLocalizations.of(context).selectTheme,
      selectedValue: selectedTheme,
      values: const [UserTheme.system, UserTheme.light, UserTheme.dark],
      labelBuilder: (theme) => _themeLabel(theme, l10n),
      iconBuilder: _themeIcon,
    );
    if (!context.mounted || theme == null) return;
    await context.read<SettingsCubit>().setTheme(theme);
  }

  Future<void> _selectLanguage(
    BuildContext context,
    UserLanguage selectedLanguage,
  ) async {
    final l10n = AppLocalizations.of(context);
    final language = await SettingsSelectionSheet.show<UserLanguage>(
      context,
      title: AppLocalizations.of(context).selectLanguage,
      selectedValue: selectedLanguage,
      values: UserLanguage.values,
      labelBuilder: (language) => language.nativeName(l10n),
    );
    if (!context.mounted || language == null) return;
    await context.read<SettingsCubit>().setLanguage(language);
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppLocalizations.of(context).appName,
      applicationVersion: '1.0.0',
      applicationLegalese: AppLocalizations.of(context)
          .aboutCopyright(DateTime.now().year),
      // TODO: Replace the placeholder with the Lenvilo app icon.
      applicationIcon: const Icon(AppIcons.store, size: AppIconSizes.hero),
      children: [Text(AppLocalizations.of(context).aboutLenviloDescription)],
    );
  }

  String _themeLabel(UserTheme theme, AppLocalizations l10n) => switch (theme) {
    UserTheme.system => l10n.themeSystem,
    UserTheme.light => l10n.themeLight,
    UserTheme.dark => l10n.themeDark,
  };

  IconData _themeIcon(UserTheme theme) => switch (theme) {
    UserTheme.system => AppIcons.themeSystem,
    UserTheme.light => AppIcons.themeLight,
    UserTheme.dark => AppIcons.themeDark,
  };
}

extension UserLanguageLabel on UserLanguage {
  String nativeName(AppLocalizations l10n) => switch (this) {
    UserLanguage.english => l10n.languageEnglish,
    UserLanguage.polish => l10n.languagePolish,
    UserLanguage.spanish => l10n.languageSpanish,
  };
}
