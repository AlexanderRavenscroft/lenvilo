import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/auth/data/auth_repository_impl.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/cart/data/cart_repository_impl.dart';
import 'package:storefront/features/cart/domain/cart_repository.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/profiles/data/address_repository_impl.dart';
import 'package:storefront/features/profiles/data/profile_repository_impl.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/profile_repository.dart';
import 'package:storefront/features/settings/domain/settings_repository.dart';
import 'package:storefront/features/settings/domain/user_settings.dart';
import 'package:storefront/features/settings/presentation/cubits/settings/settings_cubit.dart';
import 'package:storefront/features/store/data/store_repository_impl.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/features/store/presentation/cubits/wishlist/wishlist_cubit.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_theme.dart';

class LenviloApp extends StatefulWidget {
  final SettingsRepository settingsRepository;

  const LenviloApp({super.key, required this.settingsRepository});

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
        RepositoryProvider<AddressRepository>(
          create: (_) => AddressRepositoryImpl(),
        ),
        RepositoryProvider<SettingsRepository>.value(
          value: widget.settingsRepository,
        ),
        RepositoryProvider<StoreRepository>(
          create: (_) => StoreRepositoryImpl(),
        ),
        RepositoryProvider<CartRepository>(create: (_) => CartRepositoryImpl()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>.value(value: _sessionCubit),
          BlocProvider<SettingsCubit>(
            create: (context) => SettingsCubit(
              settingsRepository: context.read<SettingsRepository>(),
            ),
          ),
          BlocProvider<CartCubit>(
            create: (context) => CartCubit(
              cartRepository: context.read<CartRepository>(),
              authRepository: _authRepository,
            ),
          ),
          BlocProvider<WishlistCubit>(
            create: (context) => WishlistCubit(
              storeRepository: context.read<StoreRepository>(),
              authRepository: _authRepository,
            ),
          ),
        ],
        child: BlocListener<SessionCubit, SessionState>(
          listener: (context, state) => _router.refresh(),
          child:
              BlocSelector<
                SettingsCubit,
                SettingsState,
                ({UserTheme theme, UserLanguage language})
              >(
                selector: (state) => (
                  theme: state.settings.theme,
                  language: state.settings.language,
                ),
                builder: (context, settings) => MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context).appName,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: switch (settings.theme) {
                    UserTheme.light => ThemeMode.light,
                    UserTheme.dark => ThemeMode.dark,
                    UserTheme.system => ThemeMode.system,
                  },
                  locale: Locale(settings.language.languageCode),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  routerConfig: _router,
                  builder: EasyLoading.init(builder: BotToastInit()),
                ),
              ),
        ),
      ),
    );
  }
}
