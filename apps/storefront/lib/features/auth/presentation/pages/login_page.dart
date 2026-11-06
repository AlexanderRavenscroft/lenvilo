import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:lottie/lottie.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/presentation/auth_failure_message_mapper.dart';
import 'package:storefront/features/auth/presentation/cubits/login/login_cubit.dart';
import 'package:storefront/features/auth/presentation/widgets/oauth_login_button.dart';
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
  static final _slides = [
    SlideshowLottieSlide(
      animation: AssetLottie('assets/animations/onboarding_1.json'),
      title: 'Discover your next favorite',
      description: 'Explore new arrivals and find everyday essentials that fit your style.',
    ),
    SlideshowLottieSlide(
      animation: AssetLottie('assets/animations/onboarding_2.json'),
      title: 'Step into something new',
      description: 'Refresh your rotation with standout picks for wherever the day takes you.',
    ),
    SlideshowLottieSlide(
      animation: AssetLottie('assets/animations/onboarding_3.json'),
      title: 'Make it yours',
      description: 'Discover pieces you love and save your favorites for your next visit.',
    ),
  ];

  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        switch (state) {
          case LoginFailure():
            EasyLoading.dismiss();
            AppSnackBar.showSnackBar(
              context,
              AuthFailureMessageMapper.forSocialSignIn(state.code),
              type: SnackBarType.error,
              replacePrevious: true,
            );
          case LoginSubmitting():
            EasyLoading.show(
              status: 'Loading...',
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
                    slides: _slides,
                    titleBuilder: (slide) => slide.title,
                    descriptionBuilder: (slide) => slide.description,
                    animationBuilder: (slide) => slide.animation,
                    height: MediaQuery.of(context).size.height * 0.5,
                  ),
                  const Gap(AppSpacing.xxxl),
                  OAuthLoginButton(
                    providerName: 'Google',
                    icon: Image.asset('assets/icons/google.png'),
                    onPressed: isInProgress
                        ? null
                        : () => context.read<LoginCubit>().signInWithGoogle(),
                  ),
                  const Gap(AppSpacing.md),
                  OAuthLoginButton(
                    providerName: 'Facebook',
                    icon: const Icon(
                      Icons.facebook,
                      color: Color(0xFF0866FF),
                      size: AppIconSizes.medium,
                    ),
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
