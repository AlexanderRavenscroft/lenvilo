import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/auth/domain/auth_exception.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/utils/app_logger.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;
  bool _receivedOAuthRedirect = false;

  LoginCubit({required this._authRepository}) : super(const LoginInitial());

  bool get _isInProgress =>
      state is LoginSubmitting || state is LoginAwaitingOAuthRedirect;

  Future<void> signInWithGoogle() async {
    if (_isInProgress) return;

    emit(const LoginSubmitting());

    try {
      await _authRepository.signInWithGoogle();
      emit(const LoginSuccess());
    } on AuthException catch (exception) {
      emit(LoginFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected Google sign-in failure',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const LoginFailure(AuthExceptionCode.unknown));
    }
  }

  Future<void> signInWithFacebook() async {
    if (_isInProgress) return;

    _receivedOAuthRedirect = false;
    emit(const LoginSubmitting());

    try {
      await _authRepository.signInWithFacebook();

      if (state is LoginSubmitting) {
        emit(const LoginAwaitingOAuthRedirect());
      }
    } on AuthException catch (exception) {
      emit(LoginFailure(exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Unexpected Facebook sign-in failure',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const LoginFailure(AuthExceptionCode.unknown));
    }
  }

  void oauthRedirectReceived() {
    if (!_isInProgress) return;

    _receivedOAuthRedirect = true;
  }

  void oauthRedirectFailed() {
    if (!_isInProgress) return;

    _receivedOAuthRedirect = true;
    emit(const LoginFailure(AuthExceptionCode.unknown));
  }

  void oauthFlowReturnedWithoutRedirect() {
    if (state is! LoginAwaitingOAuthRedirect || _receivedOAuthRedirect) {
      return;
    }

    emit(const LoginFailure(AuthExceptionCode.unknown));
  }
}
