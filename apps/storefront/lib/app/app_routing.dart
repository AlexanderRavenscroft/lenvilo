import 'package:bot_toast/bot_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/main_shell.dart';
import 'package:storefront/features/auth/presentation/cubits/auth/auth_cubit.dart';
import 'package:storefront/features/auth/presentation/pages/login_page.dart';
import 'package:storefront/features/auth/presentation/pages/splash_page.dart';
import 'package:storefront/pages/home_page.dart';
import 'package:storefront/pages/profile_page.dart';
import 'package:storefront/pages/store_page.dart';
import 'package:storefront/pages/wishlist_page.dart';

enum AppRoute { splash, login, home, store, wishlist, profile }

GoRouter createAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/splash',
    observers: [BotToastNavigatorObserver()],
    redirect: (context, state) {
      final sessionState = authCubit.state;
      final location = state.matchedLocation;

      final homeLocation = state.namedLocation(AppRoute.home.name);
      final splashLocation = state.namedLocation(AppRoute.splash.name);
      final loginLocation = state.namedLocation(AppRoute.login.name);

      final isOnSplash = location == splashLocation;
      final isOnLogin = location == loginLocation;

      if (sessionState is AuthChecking || sessionState is AuthFailure) {
        return isOnSplash ? null : splashLocation;
      }

      if (sessionState is AuthUnauthenticated) {
        return isOnLogin ? null : loginLocation;
      }

      if (sessionState is AuthAuthenticated) {
        if (isOnSplash || isOnLogin) {
          return homeLocation;
        }

        return null;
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
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
