import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:storefront/features/profiles/presentation/profile_gender_label.dart';
import 'package:storefront/features/profiles/presentation/widgets/profile_tile.dart';
import 'package:storefront/theme/app_spacing.dart';

class AccountDetailsPage extends StatelessWidget {
  const AccountDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Account details',
          style: Theme.of(context).appBarTheme.titleTextStyle
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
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
                ProfileTile(
                  title: 'Full name',
                  subtitle: profile.fullName,
                  trailingLabel: 'Edit',
                  onPressed: () => _edit(context, AppRoute.editName),
                ),
                const Gap(AppSpacing.sm),
                ProfileTile(
                  title: 'Gender',
                  subtitle: profile.gender?.label ?? 'Not set',
                  trailingLabel: 'Edit',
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

    sessionCubit.profileUpdated(updatedProfile);
  }
}
