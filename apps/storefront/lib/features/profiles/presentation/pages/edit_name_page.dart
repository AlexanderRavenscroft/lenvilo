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
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class EditNamePage extends StatelessWidget {
  const EditNamePage({super.key});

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
      child: EditNameView(profile: profile),
    );
  }
}

class EditNameView extends StatefulWidget {
  final UserProfile profile;

  const EditNameView({super.key, required this.profile});

  @override
  State<EditNameView> createState() => _EditNameViewState();
}

class _EditNameViewState extends State<EditNameView> {
  final _formKey = GlobalKey<FormState>();
  bool _hasSubmitted = false;
  late final TextEditingController _fullNameController;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.profile.fullName);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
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
            AppLocalizations.of(context).profileUpdated,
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

        return PopScope<UserProfile>(
          canPop: !isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).editFullName),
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
                child: Form(
                  key: _formKey,
                  autovalidateMode: _hasSubmitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Gap(AppSpacing.sm),
                      Text(
                        AppLocalizations.of(context).fullName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(AppSpacing.md),
                      TextFormField(
                        controller: _fullNameController,
                        enabled: !isSaving,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.name],
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                        cursorColor: colors.primary,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context)
                              .enterFullNameHint,
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? AppLocalizations.of(context).enterFullNameError
                            : null,
                        onFieldSubmitted: (_) => _saveName(),
                      ),
                      const Gap(AppSpacing.xl),
                      FilledButton(
                        onPressed: isSaving ? null : _saveName,
                        child: Text(
                          isSaving
                              ? AppLocalizations.of(context).saving
                              : AppLocalizations.of(context).save,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _saveName() {
    if (!_hasSubmitted) setState(() => _hasSubmitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().editFullName(
      fullName: _fullNameController.text,
    );
  }
}
