import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:storefront/features/profiles/presentation/profile_gender_label.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/theme/app_spacing.dart';

class AccountDetailsPage extends StatelessWidget {
  const AccountDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).accountDetails)),
      body: SafeArea(
        child: BlocBuilder<SessionCubit, SessionState>(
          builder: (context, state) {
            if (state is! SessionAuthenticated) {
              return const SizedBox.shrink();
            }

            final profile = state.profile;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                AppTile(
                  title: AppLocalizations.of(context).fullName,
                  subtitle: profile.fullName,
                  trailingLabel: AppLocalizations.of(context).edit,
                  onPressed: () => _edit(context, AppRoute.editName),
                ),
                const Gap(AppSpacing.lg),
                AppTile(
                  title: AppLocalizations.of(context).genderLabel,
                  subtitle:
                      profile.gender?.label(AppLocalizations.of(context)) ??
                      AppLocalizations.of(context).notSet,
                  trailingLabel: AppLocalizations.of(context).edit,
                  onPressed: () => _edit(context, AppRoute.editGender),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, AppRoute route) async {
    final sessionCubit = context.read<SessionCubit>();
    final updatedProfile = await context.pushNamed<UserProfile>(route.name);
    if (!context.mounted || updatedProfile == null) return;

    sessionCubit.applyProfileUpdate(updatedProfile);
  }
}
