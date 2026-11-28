import 'package:admin/features/auth/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit(this._authRepository) : super(const LoginInitial());

  Future<void> signIn({required String email, required String password}) async {
    if (state is LoginSubmitting) return;
    emit(const LoginSubmitting());

    LoginState result = const LoginInitial();
    try {
      await _authRepository.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (error) {
      final message = switch (error.code) {
        'invalid_credentials' => 'Email or password is incorrect.',
        'email_not_confirmed' => 'Confirm your email before signing in.',
        'over_request_rate_limit' =>
          'Too many attempts. Try again in a minute.',
        _ => 'Could not sign in. Try again.',
      };
      result = LoginFailure(message);
    } catch (_) {
      result = const LoginFailure('Could not sign in. Try again.');
    }

    if (!isClosed) emit(result);
  }
}
