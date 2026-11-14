import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/main_shell.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/auth/presentation/pages/login_page.dart';
import 'package:storefront/features/auth/presentation/pages/splash_page.dart';
import 'package:storefront/features/cart/domain/checkout_receipt.dart';
import 'package:storefront/features/cart/presentation/pages/cart_page.dart';
import 'package:storefront/features/cart/presentation/pages/checkout_page.dart';
import 'package:storefront/features/cart/presentation/pages/receipt_page.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/pages/account_details_page.dart';
import 'package:storefront/features/profiles/presentation/pages/addresses_page.dart';
import 'package:storefront/features/profiles/presentation/pages/edit_address_page.dart';
import 'package:storefront/features/profiles/presentation/pages/edit_gender_page.dart';
import 'package:storefront/features/profiles/presentation/pages/edit_name_page.dart';
import 'package:storefront/features/profiles/presentation/pages/profile_page.dart';
import 'package:storefront/features/settings/presentation/pages/edit_settings_page.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/presentation/pages/home_page.dart';
import 'package:storefront/features/store/presentation/pages/product_details_page.dart';
import 'package:storefront/features/store/presentation/pages/store_page.dart';
import 'package:storefront/features/store/presentation/pages/wishlist_page.dart';

enum AppRoute {
  splash,
  login,
  home,
  store,
  productDetails,
  cart,
  checkout,
  receipt,
  wishlist,
  profile,
  accountDetails,
  editSettings,
  editName,
  editGender,
  editAddress,
  addresses,
}

GoRouter createAppRouter(SessionCubit sessionCubit) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    observers: [BotToastNavigatorObserver()],
    redirect: (context, state) =>
        _redirectForSession(state, sessionCubit.state),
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
                    path: 'account-details',
                    name: AppRoute.accountDetails.name,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AccountDetailsPage(),
                    routes: [
                      GoRoute(
                        path: 'edit-name',
                        name: AppRoute.editName.name,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const EditNamePage(),
                      ),
                      GoRoute(
                        path: 'edit-gender',
                        name: AppRoute.editGender.name,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const EditGenderPage(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'edit-settings',
                    name: AppRoute.editSettings.name,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const EditSettingsPage(),
                  ),
                  GoRoute(
                    path: 'addresses',
                    name: AppRoute.addresses.name,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AddressesPage(),
                    routes: [
                      GoRoute(
                        path: 'edit-address',
                        name: AppRoute.editAddress.name,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => EditAddressPage(
                          address: switch (state.extra) {
                            final UserAddress address => address,
                            _ => null,
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/products/:productId',
        name: AppRoute.productDetails.name,
        builder: (context, state) {
          final productId = int.tryParse(
            state.pathParameters['productId'] ?? '',
          );
          final extra = state.extra;
          return ProductDetailsPage(
            key: ValueKey(productId),
            productId: productId,
            initialProduct: extra is Product && extra.id == productId
                ? extra
                : null,
          );
        },
      ),
      GoRoute(
        path: '/cart',
        name: AppRoute.cart.name,
        builder: (context, state) => const CartPage(),
        routes: [
          GoRoute(
            path: 'checkout',
            name: AppRoute.checkout.name,
            builder: (context, state) => const CheckoutPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/receipt',
        name: AppRoute.receipt.name,
        redirect: (context, state) => state.extra is CheckoutReceipt
            ? null
            : state.namedLocation(AppRoute.store.name),
        builder: (context, state) =>
            ReceiptPage(receipt: state.extra as CheckoutReceipt),
      ),
    ],
  );
}

String? _redirectForSession(GoRouterState state, SessionState sessionState) {
  final location = state.matchedLocation;
  final isOnSplash = location == state.namedLocation(AppRoute.splash.name);
  final isOnLogin = location == state.namedLocation(AppRoute.login.name);

  final destination = switch (sessionState) {
    SessionChecking() || SessionAuthFailure() => AppRoute.splash,
    SessionUnauthenticated() => AppRoute.login,
    SessionProfileFailure() => AppRoute.profile,
    SessionAuthenticated() => isOnSplash || isOnLogin ? AppRoute.home : null,
  };

  if (destination == null) return null;

  final destinationLocation = state.namedLocation(destination.name);
  return location == destinationLocation ? null : destinationLocation;
}
