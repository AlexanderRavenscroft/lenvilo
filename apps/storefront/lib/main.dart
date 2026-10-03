import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:storefront/app/lenvilo_app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load();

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

  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
  );

  runApp(const LenviloApp());
}
