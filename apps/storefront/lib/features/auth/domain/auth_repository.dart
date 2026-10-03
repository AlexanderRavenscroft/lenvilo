import 'package:storefront/features/auth/domain/auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> watchUser();

  Future<void> signInWithGoogle();

  Future<void> signInWithFacebook();

  Future<void> signOut();
}
