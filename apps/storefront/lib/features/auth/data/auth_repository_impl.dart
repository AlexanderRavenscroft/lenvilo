import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:storefront/features/auth/domain/auth_exception.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/domain/auth_user.dart';
import 'package:storefront/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class AuthRepositoryImpl implements AuthRepository {
  final supabaseInstance = supabase.Supabase.instance.client;

  @override
  Stream<AuthUser?> watchUser() {
    return supabaseInstance.auth.onAuthStateChange.map(
      (data) => _mapUser(data.session?.user),
    );
  }

  AuthUser? _mapUser(supabase.User? user) {
    if (user == null) return null;

    final email = user.email;

    if (email == null) {
      throw StateError('An email/password user must have an email address.');
    }

    return AuthUser(id: user.id, email: email);
  }

  @override
  Future<void> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 3));

    final webClientId = dotenv.get('GOOGLE_WEB_CLIENT_ID');
    final iosClientId = dotenv.get('GOOGLE_IOS_CLIENT_ID');

    try {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize(
        clientId: iosClientId,
        serverClientId: webClientId,
      );

      final googleAccount = await signIn.authenticate();
      final idToken = googleAccount.authentication.idToken;

      if (idToken == null) {
        throw StateError('Google Sign-In returned no ID token.');
      }

      await supabaseInstance.auth.signInWithIdToken(
        provider: supabase.OAuthProvider.google,
        idToken: idToken,
      );
    } on supabase.AuthException catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        _mapException(exception, stackTrace),
        stackTrace,
      );
    }
  }

  @override
  Future<void> signInWithFacebook() async {
    try {
      await supabaseInstance.auth.signInWithOAuth(
        supabase.OAuthProvider.facebook,
        redirectTo: dotenv.get('AUTH_REDIRECT_URL'),
        authScreenLaunchMode: supabase.LaunchMode.externalApplication,
      );
    } on supabase.AuthException catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        _mapException(exception, stackTrace),
        stackTrace,
      );
    }
  }

  AuthException _mapException(
    supabase.AuthException exception,
    StackTrace stackTrace,
  ) {
    if (exception is supabase.AuthRetryableFetchException &&
        exception.statusCode == null) {
      return const AuthException(AuthExceptionCode.network);
    }
    switch (exception.code) {
      case 'email_not_confirmed':
      case 'provider_email_needs_verification':
        return const AuthException(AuthExceptionCode.emailNotConfirmed);
      case 'user_banned':
        return const AuthException(AuthExceptionCode.userDisabled);
      case 'over_request_rate_limit':
        return const AuthException(AuthExceptionCode.tooManyRequests);
      case 'signup_disabled':
      case 'provider_disabled':
      case 'oauth_provider_not_supported':
        return const AuthException(AuthExceptionCode.operationNotAllowed);
      default:
        log.e(
          'Unhandled Supabase Auth error: ${exception.code} (HTTP ${exception.statusCode})',
          error: exception,
          stackTrace: stackTrace,
        );
        return const AuthException(AuthExceptionCode.unknown);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await supabaseInstance.auth.signOut();
    } on supabase.AuthException catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        _mapException(exception, stackTrace),
        stackTrace,
      );
    }
  }
}
