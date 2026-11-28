import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:lenvilo_config/lenvilo_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storefront/app/lenvilo_app.dart';
import 'package:storefront/features/settings/data/settings_repository_impl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await dotenv.load(fileName: lenviloEnvAsset);
  validateStorefrontEnvironment(dotenv.env);

  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
  );

  final prefs = await SharedPreferences.getInstance();
  final settingsRepository = SettingsRepositoryImpl(prefs);

  runApp(LenviloApp(settingsRepository: settingsRepository));
}
