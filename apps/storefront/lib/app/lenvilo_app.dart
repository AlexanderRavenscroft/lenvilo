import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/auth/data/auth_repository_impl.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/profiles/data/profile_repository_impl.dart';
import 'package:storefront/features/profiles/domain/profile_repository.dart';
import 'package:storefront/theme/app_theme.dart';

class LenviloApp extends StatefulWidget {
  const LenviloApp({super.key});

  @override
  State<LenviloApp> createState() => _LenviloAppState();
}

class _LenviloAppState extends State<LenviloApp> {
  late final AuthRepository _authRepository;
  late final ProfileRepository _profileRepository;
  late final SessionCubit _sessionCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepositoryImpl();
    _profileRepository = ProfileRepositoryImpl();
    _sessionCubit = SessionCubit(
      authRepository: _authRepository,
      profileRepository: _profileRepository,
    );
    _router = createAppRouter(_sessionCubit);
  }

  @override
  void dispose() {
    _router.dispose();
    _sessionCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<ProfileRepository>.value(value: _profileRepository),
      ],
      child: BlocProvider.value(
        value: _sessionCubit,
        child: BlocListener<SessionCubit, SessionState>(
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
