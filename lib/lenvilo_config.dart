const lenviloEnvAsset = 'packages/lenvilo_config/.env';

const _supabaseKeys = ['SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY'];

void validateAdminEnvironment(Map<String, String> env) {
  _validateEnvironment(env, _supabaseKeys);
}

void validateStorefrontEnvironment(Map<String, String> env) {
  _validateEnvironment(env, const [
    ..._supabaseKeys,
    'GOOGLE_WEB_CLIENT_ID',
    'GOOGLE_IOS_CLIENT_ID',
    'AUTH_REDIRECT_URL',
    'STRIPE_PUBLISHABLE_KEY',
  ]);
}

void _validateEnvironment(Map<String, String> env, List<String> requiredKeys) {
  final missingKeys = [
    for (final key in requiredKeys)
      if (env[key]?.trim().isNotEmpty != true) key,
  ];

  if (missingKeys.isNotEmpty) {
    throw StateError(
      'Set these missing or blank variables in the repo-root .env: '
      '${missingKeys.join(', ')}.',
    );
  }
}
