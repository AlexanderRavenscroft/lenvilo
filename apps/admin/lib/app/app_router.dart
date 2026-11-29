import 'package:admin/app/admin_shell.dart';
import 'package:admin/features/brands/brands_page.dart';
import 'package:admin/features/categories/categories_page.dart';
import 'package:admin/features/home_banners/home_banners_page.dart';
import 'package:admin/features/orders/orders_page.dart';
import 'package:admin/features/products/products_page.dart';
import 'package:admin/features/promo_codes/promo_codes_page.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

enum AdminRoute {
  orders('/orders', 'Orders', OrdersPage()),
  products('/products', 'Products', ProductsPage()),
  categories('/categories', 'Categories', CategoriesPage()),
  brands('/brands', 'Brands', BrandsPage()),
  homeBanners('/home-banners', 'Home banners', HomeBannersPage()),
  promoCodes('/promo-codes', 'Promo codes', PromoCodesPage());

  final String path;
  final String label;
  final Widget page;

  const AdminRoute(this.path, this.label, this.page);
}

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AdminRoute.orders.path),
      ShellRoute(
        builder: (_, state, child) {
          return AdminShell(
            currentRoute: AdminRoute.values.firstWhere(
              (route) => route.path == state.uri.path,
            ),
            child: child,
          );
        },
        routes: [
          for (final route in AdminRoute.values)
            GoRoute(
              path: route.path,
              pageBuilder: (_, state) =>
                  NoTransitionPage(key: state.pageKey, child: route.page),
            ),
        ],
      ),
    ],
  );
}
