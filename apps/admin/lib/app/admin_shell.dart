import 'package:admin/features/auth/cubits/auth/auth_cubit.dart';
import 'package:admin/features/auth/login_page.dart';
import 'package:admin/features/brands/brands_page.dart';
import 'package:admin/features/categories/categories_page.dart';
import 'package:admin/features/home_banners/home_banners_page.dart';
import 'package:admin/features/orders/orders_page.dart';
import 'package:admin/features/products/products_page.dart';
import 'package:admin/features/promo_codes/promo_codes_page.dart';
import 'package:admin/theme/app_radius.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

enum AdminSection {
  orders('/orders', 'Orders', Icons.receipt_long_outlined, OrdersPage()),
  products('/products', 'Products', Icons.inventory_2_outlined, ProductsPage()),
  categories(
    '/categories',
    'Categories',
    Icons.category_outlined,
    CategoriesPage(),
  ),
  brands('/brands', 'Brands', Icons.verified_outlined, BrandsPage()),
  homeBanners(
    '/home-banners',
    'Home banners',
    Icons.image_outlined,
    HomeBannersPage(),
  ),
  promoCodes(
    '/promo-codes',
    'Promo codes',
    Icons.local_offer_outlined,
    PromoCodesPage(),
  );

  final String path;
  final String label;
  final IconData icon;
  final Widget page;

  const AdminSection(this.path, this.label, this.icon, this.page);
}

class AdminShell extends StatefulWidget {
  final AdminSection section;
  final Widget child;

  const AdminShell({super.key, required this.section, required this.child});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _signingOut = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    switch (auth) {
      case AuthSignedOut():
        return const LoginPage();
      case AuthChecking():
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthCheckFailed():
        return _statusPage(context, 'Could not check access');
      case AuthAccessDenied():
        return _statusPage(context, 'Access denied');
      case AuthAuthorized(:final user):
        return _panel(context, user);
    }
  }

  Widget _panel(BuildContext context, User user) {
    final showSidebar = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      appBar: showSidebar ? null : AppBar(title: Text(widget.section.label)),
      drawer: showSidebar
          ? null
          : Drawer(
              width: 240,
              child: Builder(
                builder: (context) => _navigation(
                  context,
                  user,
                  closeDrawer: Scaffold.of(context).closeDrawer,
                ),
              ),
            ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSidebar) ...[
            SizedBox(width: 240, child: _navigation(context, user)),
            VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ],
          Expanded(child: widget.child),
        ],
      ),
    );
  }

  Widget _navigation(
    BuildContext context,
    User user, {
    VoidCallback? closeDrawer,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainer,
      child: SafeArea(
        minimum: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: ListTileTheme(
          data: ListTileThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            selectedColor: colors.onPrimaryContainer,
            selectedTileColor: colors.primaryContainer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.asset(
                        'assets/lenvilo.png',
                        width: 48,
                        height: 48,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lenvilo',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Admin', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  children: [
                    for (final section in AdminSection.values)
                      ListTile(
                        leading: Icon(section.icon),
                        title: Text(section.label),
                        selected: section == widget.section,
                        onTap: () {
                          closeDrawer?.call();
                          if (section != widget.section) {
                            context.go(section.path);
                          }
                        },
                      ),
                  ],
                ),
              ),
              Divider(
                indent: AppSpacing.md,
                endIndent: AppSpacing.md,
                color: colors.outlineVariant,
              ),
              _accountFooter(context, user, closeDrawer),
            ],
          ),
        ),
      ),
    );
  }

  Widget _accountFooter(
    BuildContext context,
    User user,
    VoidCallback? closeDrawer,
  ) {
    final theme = Theme.of(context);
    final rawName = user.userMetadata?['full_name'];
    final fullName = rawName is String ? rawName.trim() : '';
    final name = fullName.isEmpty ? 'Admin' : fullName;
    final email = user.email;

    return ListTile(
      contentPadding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.sm,
      ),
      horizontalTitleGap: AppSpacing.sm,
      minLeadingWidth: 36,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        child: const Icon(Icons.person_outline),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: email == null
          ? null
          : Tooltip(
              message: email,
              excludeFromSemantics: true,
              child: Text(
                email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
      trailing: IconButton(
        tooltip: 'Sign out',
        icon: const Icon(Icons.logout),
        onPressed: _signingOut
            ? null
            : () {
                closeDrawer?.call();
                _signOut();
              },
      ),
    );
  }

  Widget _statusPage(BuildContext context, String title) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: _signingOut ? null : _signOut,
            child: const Text('Sign out'),
          ),
        ],
      ),
    ),
  );

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await context.read<AuthCubit>().signOut();
    } catch (_) {
      if (mounted) {
        AdminSnackbar.show(
          context,
          'Could not sign out. Try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }
}
