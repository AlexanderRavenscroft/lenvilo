import 'package:admin/app/lenvilo_admin_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:lenvilo_config/lenvilo_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BrowserContextMenu.disableContextMenu();

  await dotenv.load(fileName: lenviloEnvAsset);
  validateAdminEnvironment(dotenv.env);

  final supabase = await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
  );

  runApp(LenviloAdminApp(auth: supabase.client.auth));
}
