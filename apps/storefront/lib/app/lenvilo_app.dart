import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/auth/data/auth_repository_impl.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/presentation/cubits/auth/auth_cubit.dart';
import 'package:storefront/theme/app_theme.dart';

class LenviloApp extends StatefulWidget {
  const LenviloApp({super.key});

  @override
  State<LenviloApp> createState() => _LenviloAppState();
}

class _LenviloAppState extends State<LenviloApp> {
  late final AuthRepository _authRepository;
  late final AuthCubit _authCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepositoryImpl();
    _authCubit = AuthCubit(authRepository: _authRepository);
    _router = createAppRouter(_authCubit);
  }

  @override
  void dispose() {
    _router.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: _authRepository,
      child: BlocProvider.value(
        value: _authCubit,
        child: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) => _router.refresh(),
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Lenvilo',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            routerConfig: _router,
            builder: EasyLoading.init(builder: BotToastInit()),
          ),
        ),
      ),
    );
  }
}
