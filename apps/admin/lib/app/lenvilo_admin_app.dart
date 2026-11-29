import 'package:admin/app/app_router.dart';
import 'package:admin/features/auth/auth_repository.dart';
import 'package:admin/features/auth/cubits/auth/auth_cubit.dart';
import 'package:admin/features/brands/brands_repository.dart';
import 'package:admin/features/categories/categories_repository.dart';
import 'package:admin/features/home_banners/home_banners_repository.dart';
import 'package:admin/features/orders/orders_repository.dart';
import 'package:admin/features/products/products_repository.dart';
import 'package:admin/features/promo_codes/promo_codes_repository.dart';
import 'package:admin/theme/app_theme.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

class LenviloAdminApp extends StatefulWidget {
  final SupabaseClient client;

  const LenviloAdminApp({super.key, required this.client});

  @override
  State<LenviloAdminApp> createState() => _LenviloAdminAppState();
}

class _LenviloAdminAppState extends State<LenviloAdminApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository(widget.client.auth)),
        RepositoryProvider(create: (_) => BrandsRepository(widget.client)),
        RepositoryProvider(create: (_) => CategoriesRepository(widget.client)),
        RepositoryProvider(create: (_) => HomeBannersRepository(widget.client)),
        RepositoryProvider(create: (_) => OrdersRepository(widget.client)),
        RepositoryProvider(create: (_) => PromoCodesRepository(widget.client)),
        RepositoryProvider(
          create: (context) => ProductsRepository(
            widget.client,
            context.read<BrandsRepository>(),
            context.read<CategoriesRepository>(),
          ),
        ),
      ],
      child: BlocProvider(
        create: (context) => AuthCubit(context.read<AuthRepository>()),
        child: MaterialApp.router(
          title: 'Lenvilo Admin',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.data,
          routerConfig: _router,
          builder: (_, child) => AdminSnackbar(child: child!),
        ),
      ),
    );
  }
}
