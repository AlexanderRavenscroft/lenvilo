import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';
import 'package:storefront/features/settings/presentation/cubits/settings_cubit/settings_cubit.dart';
import 'package:storefront/features/settings/presentation/settings_failure_message_mapper.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class EditSettingsPage extends StatelessWidget {
  const EditSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is SettingsFailure) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            SettingsFailureMessageMapper.forSave(state.code),
            type: SnackBarType.error,
          );
        }
        if (state is SettingsSaving) {
          EasyLoading.show(
            status: 'Loading...',
            maskType: EasyLoadingMaskType.black,
          );
        }
        if (state is SettingsReady) {
          EasyLoading.dismiss();
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('App settings')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppTile(
                title: 'Theme',
                child: SegmentedButton<UserTheme>(
                  segments: [
                    ButtonSegment(
                      value: UserTheme.system,
                      label: const Text('System'),
                      icon: Icon(
                        AppIcons.themeSystem,
                        fill: state.settings.theme == UserTheme.system ? 1 : 0,
                      ),
                    ),
                    ButtonSegment(
                      value: UserTheme.light,
                      label: const Text('Light'),
                      icon: Icon(
                        AppIcons.themeLight,
                        fill: state.settings.theme == UserTheme.light ? 1 : 0,
                      ),
                    ),
                    ButtonSegment(
                      value: UserTheme.dark,
                      label: const Text('Dark'),
                      icon: Icon(
                        AppIcons.themeDark,
                        fill: state.settings.theme == UserTheme.dark ? 1 : 0,
                      ),
                    ),
                  ],
                  selected: {state.settings.theme},
                  showSelectedIcon: false,
                  onSelectionChanged: state.isBusy
                      ? null
                      : (selection) => context.read<SettingsCubit>().setTheme(
                          selection.single,
                        ),
                ),
              ),
              const Gap(AppSpacing.lg),
              AppTile(
                title: 'Language',
                child: SegmentedButton<UserLanguage>(
                  segments: const [
                    ButtonSegment(
                      value: UserLanguage.english,
                      label: Text('EN'),
                    ),
                    ButtonSegment(
                      value: UserLanguage.polish,
                      label: Text('PL'),
                    ),
                  ],
                  selected: {state.settings.language},
                  showSelectedIcon: false,
                  onSelectionChanged: state.isBusy
                      ? null
                      : (selection) => context
                            .read<SettingsCubit>()
                            .setLanguage(selection.single),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
