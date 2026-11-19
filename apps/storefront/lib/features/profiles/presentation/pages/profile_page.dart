import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/shared/widgets/curved_background.dart';
import 'package:storefront/theme/app_icons.dart';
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

    final appBar = AppBar(
      title: Text(
        AppLocalizations.of(context).profileTabLabel,
        style: theme.appBarTheme.titleTextStyle?.copyWith(
          color: theme.colorScheme.onPrimary,
        ),
      ),
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
    );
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
                    AppTile(
                      title: AppLocalizations.of(context).yourFavorites,
                      subtitle: AppLocalizations.of(context).savedFinds,
                      icon: AppIcons.wishlist,
                      emphasized: true,
                      onPressed: () => context.goNamed(AppRoute.wishlist.name),
                    ),
                    const Gap(_tileSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).yourCart,
                      icon: AppIcons.cart,
                      emphasized: true,
                      onPressed: () => context.pushNamed(AppRoute.cart.name),
                    ),
                    const Gap(AppSpacing.xl),

                    Text(
                      AppLocalizations.of(context).settingsSection,
                      style: sectionTitleStyle,
                    ),
                    const Gap(_headerSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).accountDetails,
                      onPressed: () =>
                          context.pushNamed(AppRoute.accountDetails.name),
                    ),
                    const Gap(_tileSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).savedAddresses,
                      onPressed: () =>
                          context.pushNamed(AppRoute.addresses.name),
                    ),
                    const Gap(_tileSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).appSettings,
                      onPressed: () =>
                          context.pushNamed(AppRoute.settings.name),
                    ),
                    const Gap(AppSpacing.xxl),

                    Text(
                      AppLocalizations.of(context).shortcuts,
                      style: sectionTitleStyle,
                    ),
                    const Gap(_headerSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).browseProducts,
                      onPressed: () => context.goNamed(AppRoute.store.name),
                    ),
                    const Gap(_tileSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).storeHome,
                      onPressed: () => context.goNamed(AppRoute.home.name),
                    ),
                    const Gap(_tileSpacing),
                    AppTile(
                      title: AppLocalizations.of(context).reviewCheckout,
                      onPressed: () =>
                          context.pushNamed(AppRoute.checkout.name),
                    ),
                    const Gap(AppSpacing.lg),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: () => context.read<SessionCubit>().signOut(),
                        style: TextButton.styleFrom(
                          overlayColor: theme.colorScheme.error,
                        ),
                        child: Text(
                          AppLocalizations.of(context).signOut,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w500,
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
        fullName.isEmpty
            ? AppLocalizations.of(context).welcome
            : AppLocalizations.of(context).welcomeByName(firstName),
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineLarge?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    if (state is SessionProfileFailure) {
      final message = ProfileFailureMessageMapper.forLoad(
        AppLocalizations.of(context),
        state.code,
      );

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
            child: Text(AppLocalizations.of(context).tryAgain),
          ),
        ],
      );
    }

    return Center(child: CircularProgressIndicator(color: foregroundColor));
  }
}
