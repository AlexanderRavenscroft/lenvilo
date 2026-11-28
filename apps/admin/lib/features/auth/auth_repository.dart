import 'package:supabase_flutter/supabase_flutter.dart';

final class AuthRepository {
  final GoTrueClient _auth;

  AuthRepository(this._auth);

  Session? get currentSession => _auth.currentSession;

  Stream<Session?> watchAuthState() =>
      _auth.onAuthStateChange.map((change) => change.session);

  Future<User?> getAdminUser(String accessToken) async {
    final response = await _auth.getUser(accessToken);
    final user = response.user;
    if (user?.appMetadata['is_admin'] == true) return user;
    return null;
  }

  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();
}
