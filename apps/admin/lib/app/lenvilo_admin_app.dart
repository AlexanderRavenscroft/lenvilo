import 'package:admin/app/app_router.dart';
import 'package:admin/features/auth/auth_repository.dart';
import 'package:admin/features/auth/cubits/auth/auth_cubit.dart';
import 'package:admin/theme/app_theme.dart';
import 'package:admin/widgets/admin_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show GoTrueClient;

class LenviloAdminApp extends StatefulWidget {
  final GoTrueClient auth;

  const LenviloAdminApp({super.key, required this.auth});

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
    return RepositoryProvider(
      create: (_) => AuthRepository(widget.auth),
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
