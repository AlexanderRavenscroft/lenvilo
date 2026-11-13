import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storefront/app/lenvilo_app.dart';
import 'package:storefront/features/settings/data/settings_repository_impl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await dotenv.load();
  _validateEnvironment();

  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
  );

  final prefs = await SharedPreferences.getInstance();
  final settingsRepository = SettingsRepositoryImpl(prefs);

  runApp(LenviloApp(settingsRepository: settingsRepository));
}

void _validateEnvironment() {
  if (!dotenv.isEveryDefined(['SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY'])) {
    throw StateError('Missing or empty Supabase environment configuration.');
  }

  if (!dotenv.isEveryDefined([
    'GOOGLE_WEB_CLIENT_ID',
    'GOOGLE_IOS_CLIENT_ID',
  ])) {
    throw StateError(
      'Missing or empty Google Sign-In environment configuration.',
    );
  }

  if (!dotenv.isEveryDefined(['AUTH_REDIRECT_URL'])) {
    throw StateError(
      'Missing or empty OAuth redirect environment configuration.',
    );
  }

  if (!dotenv.isEveryDefined(['STRIPE_PUBLISHABLE_KEY'])) {
    throw StateError('Missing or empty Stripe environment configuration.');
  }
}
