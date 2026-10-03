import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/auth/domain/auth_exception.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/domain/auth_user.dart';
import 'package:storefront/utils/app_logger.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  late final StreamSubscription<AuthUser?> _authSubscription;

  AuthCubit({required this._authRepository}) : super(const AuthChecking()) {
    _authSubscription = _authRepository
        .watchUser()
        .distinct((previous, next) => previous?.id == next?.id)
        .listen(
          (user) {
            if (user == null) {
              emit(const AuthUnauthenticated());
            } else {
              emit(AuthAuthenticated(user: user));
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            log.e(
              'Auth state stream failed',
              error: error,
              stackTrace: stackTrace,
            );
            if (state is AuthChecking) {
              emit(const AuthUnauthenticated());
            }
          },
        );
  }

  Future<void> signOut() => _authRepository.signOut();

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    await super.close();
  }
}
