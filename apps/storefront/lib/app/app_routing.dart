import 'package:go_router/go_router.dart';
import 'package:storefront/app/main_shell.dart';
import 'package:storefront/features/auth/presentation/pages/login_page.dart';
import 'package:storefront/pages/home_page.dart';
import 'package:storefront/pages/profile_page.dart';
import 'package:storefront/pages/store_page.dart';
import 'package:storefront/pages/wishlist_page.dart';

enum AppRoute { login, home, store, wishlist, profile }

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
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
