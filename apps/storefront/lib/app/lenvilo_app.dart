import 'package:flutter/material.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/theme/app_theme.dart';

class LenviloApp extends StatelessWidget {
  const LenviloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Lenvilo',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
