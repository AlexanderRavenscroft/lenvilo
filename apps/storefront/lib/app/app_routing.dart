import 'package:bot_toast/bot_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/main_shell.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/auth/presentation/pages/login_page.dart';
import 'package:storefront/features/auth/presentation/pages/splash_page.dart';
import 'package:storefront/features/profiles/presentation/pages/edit_profile_page.dart';
import 'package:storefront/features/profiles/presentation/pages/profile_page.dart';
import 'package:storefront/pages/home_page.dart';
import 'package:storefront/pages/store_page.dart';
import 'package:storefront/pages/wishlist_page.dart';

enum AppRoute { splash, login, home, store, wishlist, profile, editProfile }

GoRouter createAppRouter(SessionCubit sessionCubit) {
  return GoRouter(
    initialLocation: '/splash',
    observers: [BotToastNavigatorObserver()],
    redirect: (context, state) {
      final sessionState = sessionCubit.state;
      final location = state.matchedLocation;

      final homeLocation = state.namedLocation(AppRoute.home.name);
      final splashLocation = state.namedLocation(AppRoute.splash.name);
      final loginLocation = state.namedLocation(AppRoute.login.name);
      final profileLocation = state.namedLocation(AppRoute.profile.name);
      final isOnSplash = location == splashLocation;
      final isOnLogin = location == loginLocation;

      if (sessionState is SessionChecking || sessionState is SessionFailure) {
        return isOnSplash ? null : splashLocation;
      }

      if (sessionState is SessionUnauthenticated) {
        return isOnLogin ? null : loginLocation;
      }

      if (sessionState is SessionNeedsProfile ||
          sessionState is SessionProfileFailure) {
        return location == profileLocation ? null : profileLocation;
      }

      if (sessionState is SessionAuthenticated && (isOnSplash || isOnLogin)) {
        return homeLocation;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: AppRoute.splash.name,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: AppRoute.login.name,
        builder: (context, state) => const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: AppRoute.home.name,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/store',
                name: AppRoute.store.name,
                builder: (context, state) => const StorePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wishlist',
                name: AppRoute.wishlist.name,
                builder: (context, state) => const WishlistPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: AppRoute.profile.name,
                builder: (context, state) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: AppRoute.editProfile.name,
                    builder: (context, state) => const EditProfilePage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
