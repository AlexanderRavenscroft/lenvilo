import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/profile_repository.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:storefront/features/profiles/presentation/cubits/edit_profile/edit_profile_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/features/profiles/presentation/profile_gender_label.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class EditGenderPage extends StatelessWidget {
  const EditGenderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionState = context.read<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) {
      return const SizedBox.shrink();
    }

    final profile = sessionState.profile;
    return BlocProvider(
      create: (context) => EditProfileCubit(
        profileRepository: context.read<ProfileRepository>(),
        userId: profile.id,
      ),
      child: EditGenderView(profile: profile),
    );
  }
}

class EditGenderView extends StatefulWidget {
  final UserProfile profile;

  const EditGenderView({super.key, required this.profile});

  @override
  State<EditGenderView> createState() => _EditGenderViewState();
}

class _EditGenderViewState extends State<EditGenderView> {
  ProfileGender? _selectedGender;

  @override
  void initState() {
    super.initState();
    _selectedGender = widget.profile.gender;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listener: (context, state) {
        if (state is EditProfileSuccess) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            AppLocalizations.of(context).genderUpdated,
          );
          context.pop<UserProfile>(state.profile);
        } else if (state is EditProfileSaving) {
          EasyLoading.show(
            status: AppLocalizations.of(context).saving,
            maskType: EasyLoadingMaskType.black,
          );
        } else if (state is EditProfileFailure) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            ProfileFailureMessageMapper.forSave(
              AppLocalizations.of(context),
              state.code,
            ),
            type: SnackBarType.error,
          );
        }
      },
      builder: (context, state) {
        final isSaving = state is EditProfileSaving;
        final canSave =
            !isSaving &&
            _selectedGender != null &&
            _selectedGender != widget.profile.gender;

        return PopScope<UserProfile>(
          canPop: !isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).editGender),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  onPressed: isSaving ? null : () => context.pop(),
                  tooltip: AppLocalizations.of(context).close,
                  icon: const Icon(AppIcons.close),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Gap(AppSpacing.sm),
                    Text(
                      AppLocalizations.of(context).editGender,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Gap(AppSpacing.md),
                    Material(
                      color: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(color: colors.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: RadioGroup<ProfileGender>(
                        groupValue: _selectedGender,
                        onChanged: (gender) {
                          if (isSaving) return;
                          setState(() => _selectedGender = gender);
                        },
                        child: Column(
                          children: [
                            for (final gender in ProfileGender.values) ...[
                              if (gender != ProfileGender.values.first)
                                Divider(
                                  height: 1,
                                  color: colors.outlineVariant,
                                ),
                              RadioListTile<ProfileGender>(
                                value: gender,
                                enabled: !isSaving,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                  vertical: AppSpacing.sm,
                                ),
                                title: Text(
                                  gender.label(AppLocalizations.of(context)),
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FilledButton(
                  onPressed: canSave ? _saveGender : null,
                  child: Text(
                    isSaving
                        ? AppLocalizations.of(context).saving
                        : AppLocalizations.of(context).save,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _saveGender() {
    final gender = _selectedGender;
    if (gender == null || gender == widget.profile.gender) return;

    context.read<EditProfileCubit>().editGender(gender: gender);
  }
}
