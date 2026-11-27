import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:lottie/lottie.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/presentation/auth_failure_message_mapper.dart';
import 'package:storefront/features/auth/presentation/cubits/login/login_cubit.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/shared/widgets/slideshow.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          LoginCubit(authRepository: context.read<AuthRepository>()),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatelessWidget {
  static List<SlideshowLottieSlide> _slides(AppLocalizations l10n) => [
    SlideshowLottieSlide(
      animation: AssetLottie('assets/animations/onboarding_1.json'),
      title: l10n.onboardingDiscoverTitle,
      description: l10n.onboardingDiscoverDescription,
    ),
    SlideshowLottieSlide(
      animation: AssetLottie('assets/animations/onboarding_2.json'),
      title: l10n.onboardingRefreshTitle,
      description: l10n.onboardingRefreshDescription,
    ),
    SlideshowLottieSlide(
      animation: AssetLottie('assets/animations/onboarding_3.json'),
      title: l10n.onboardingFavoritesTitle,
      description: l10n.onboardingFavoritesDescription,
    ),
  ];

  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final slides = _slides(AppLocalizations.of(context));
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        switch (state) {
          case LoginFailure():
            EasyLoading.dismiss();
            AppSnackBar.showSnackBar(
              context,
              AuthFailureMessageMapper.forSocialSignIn(
                AppLocalizations.of(context),
                state.code,
              ),
              type: SnackBarType.error,
            );
          case LoginSubmitting():
            EasyLoading.show(
              status: AppLocalizations.of(context).signInLoading,
              maskType: EasyLoadingMaskType.black,
            );
          case LoginInitial():
            EasyLoading.dismiss();
        }
      },

      builder: (context, state) {
        final isInProgress = state is LoginSubmitting;

        return Scaffold(
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: [
                  Slideshow<SlideshowLottieSlide>.lottie(
                    slides: slides,
                    titleBuilder: (slide) => slide.title,
                    descriptionBuilder: (slide) => slide.description,
                    animationBuilder: (slide) => slide.animation,
                    height: MediaQuery.of(context).size.height * 0.5,
                  ),
                  const Gap(AppSpacing.xxxl),
                  _OAuthLoginButton(
                    providerName: 'Google',
                    icon: Image.asset('assets/icons/google.png'),
                    onPressed: isInProgress
                        ? null
                        : () => context.read<LoginCubit>().signInWithGoogle(),
                  ),
                  const Gap(AppSpacing.md),
                  _OAuthLoginButton(
                    providerName: 'Facebook',
                    icon: Image.asset('assets/icons/facebook.png'),
                    onPressed: isInProgress
                        ? null
                        : () => context.read<LoginCubit>().signInWithFacebook(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OAuthLoginButton extends StatelessWidget {
  final String providerName;
  final Widget icon;
  final VoidCallback? onPressed;

  const _OAuthLoginButton({
    required this.providerName,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: AppIconSizes.medium,
            child: Center(child: icon),
          ),
          const Gap(AppSpacing.md),
          Flexible(
            child: Text(
              AppLocalizations.of(context).continueWithProvider(providerName),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
