import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/features/profiles/presentation/widgets/profile_tile.dart';
import 'package:storefront/shared/widgets/curved_background.dart';
import 'package:storefront/theme/app_spacing.dart';

class ProfilePage extends StatelessWidget {
  static const _tileSpacing = AppSpacing.sm;
  static const _headerSpacing = AppSpacing.lg;

  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sectionTitleStyle = theme.textTheme.titleLarge?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w700,
    );

    final appBar = AppBar(title: const Text('Profile'));
    final topInset =
        MediaQuery.paddingOf(context).top +
        AppBar.preferredHeightFor(context, appBar.preferredSize);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: appBar,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: CurvedBackground(height: 300 + topInset),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: topInset,
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Gap(AppSpacing.xxl),
                    BlocBuilder<SessionCubit, SessionState>(
                      builder: (context, state) =>
                          _buildProfileHeader(context, state),
                    ),
                    const Gap(AppSpacing.xxxl),
                    const ProfileTile(
                      title: 'Your points',
                      subtitle: '3544 points',
                      icon: Icons.stars_rounded,
                      emphasized: true,
                    ),
                    const Gap(_tileSpacing),
                    const ProfileTile(
                      title: 'Your coupons and rewards',
                      icon: Icons.local_activity_rounded,
                      emphasized: true,
                    ),
                    const Gap(AppSpacing.xl),

                    Text('Settings', style: sectionTitleStyle),
                    const Gap(_headerSpacing),
                    ProfileTile(
                      title: 'Account settings',
                      onPressed: () => _editProfile(context),
                    ),
                    const Gap(_tileSpacing),
                    const ProfileTile(title: 'App settings'),
                    const Gap(AppSpacing.xxl),

                    Text('Shortcuts', style: sectionTitleStyle),
                    const Gap(_headerSpacing),
                    const ProfileTile(title: 'Find a store'),
                    const Gap(_tileSpacing),
                    const ProfileTile(title: 'Redeem a code'),
                    const Gap(_tileSpacing),
                    const ProfileTile(title: 'Invite friends'),
                    const Gap(AppSpacing.xxl),

                    Text('Your payments', style: sectionTitleStyle),
                    const Gap(_headerSpacing),
                    const ProfileTile(title: 'Payment methods'),
                    const Gap(_tileSpacing),
                    const ProfileTile(title: 'Redeem a code'),
                    const Gap(_tileSpacing),
                    const ProfileTile(title: 'Invite friends'),
                    const Gap(AppSpacing.lg),

                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: () => context.read<SessionCubit>().signOut(),
                        child: Text(
                          'Sign out',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight(500),
                          ),
                        ),
                      ),
                    ),
                    const Gap(AppSpacing.xxl),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, SessionState state) {
    final theme = Theme.of(context);
    final foregroundColor = theme.colorScheme.onPrimary;

    if (state is SessionAuthenticated) {
      final fullName = state.profile.fullName.trim();
      final firstName = fullName.split(RegExp(r'\s+')).first;

      return Text(
        fullName.isEmpty ? 'Welcome!' : 'Welcome, $firstName!',
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineLarge?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    if (state is SessionNeedsProfile || state is SessionProfileFailure) {
      final message = state is SessionProfileFailure
          ? ProfileFailureMessageMapper.forLoad(state.code)
          : 'Your profile has not been created yet.';

      return Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: foregroundColor),
          ),
          const Gap(AppSpacing.sm),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: foregroundColor),
            onPressed: () => context.read<SessionCubit>().retry(),
            child: const Text('Try again'),
          ),
        ],
      );
    }

    return Center(child: CircularProgressIndicator(color: foregroundColor));
  }

  Future<void> _editProfile(BuildContext context) async {
    final sessionCubit = context.read<SessionCubit>();
    final updatedProfile = await context.pushNamed<UserProfile>(
      AppRoute.editProfile.name,
    );
    if (!context.mounted || updatedProfile == null) return;

    sessionCubit.profileUpdated(updatedProfile);
  }
}
