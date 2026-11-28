import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/auth/domain/auth_exception.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit({required this._authRepository}) : super(const LoginInitial());

  bool get _isInProgress => state is LoginSubmitting;

  Future<void> signInWithGoogle() async {
    if (_isInProgress) return;

    emit(const LoginSubmitting());

    try {
      await _authRepository.signInWithGoogle();

      if (!isClosed) emit(const LoginInitial());
    } on AuthException catch (exception) {
      if (!isClosed) emit(LoginFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected Google sign-in failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(const LoginFailure(AuthExceptionCode.unknown));
    }
  }

  Future<void> signInWithFacebook() async {
    if (_isInProgress) return;

    emit(const LoginSubmitting());

    try {
      await _authRepository.signInWithFacebook();

      if (!isClosed) emit(const LoginInitial());
    } on AuthException catch (exception) {
      if (!isClosed) emit(LoginFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected Facebook sign-in failure',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(const LoginFailure(AuthExceptionCode.unknown));
    }
  }
}
