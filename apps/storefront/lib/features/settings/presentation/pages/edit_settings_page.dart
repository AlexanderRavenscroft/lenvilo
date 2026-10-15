import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/settings/domain/settings_exception.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';
import 'package:storefront/features/settings/presentation/cubits/settings_cubit/settings_cubit.dart';
import 'package:storefront/features/settings/presentation/settings_failure_message_mapper.dart';
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/theme/app_spacing.dart';

class EditSettingsPage extends StatelessWidget {
  const EditSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state.status == SettingsStatus.failure) {
          EasyLoading.dismiss();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                SettingsFailureMessageMapper.forSave(
                  state.error ?? SettingsExceptionCode.unknown,
                ),
              ),
            ),
          );
        }
        if (state.status == SettingsStatus.saving) {
          EasyLoading.show(
            status: 'Loading...',
            maskType: EasyLoadingMaskType.black,
          );
        }
        if (state.status == SettingsStatus.ready) {
          EasyLoading.dismiss();
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(
            'App settings',
            style: theme.appBarTheme.titleTextStyle?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          backgroundColor: theme.colorScheme.surface,
          foregroundColor: theme.colorScheme.onSurface,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppTile(
                title: 'Theme',
                child: SegmentedButton<UserTheme>(
                  segments: const [
                    ButtonSegment(
                      value: UserTheme.system,
                      label: Text('System'),
                      //TODO Add an icon
                    ),
                    ButtonSegment(
                      value: UserTheme.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_rounded),
                    ),
                    ButtonSegment(
                      value: UserTheme.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_rounded),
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
              Gap(AppSpacing.lg),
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
