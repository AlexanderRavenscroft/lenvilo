import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/auth/domain/auth_exception.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/domain/auth_user.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/profile_repository.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

part 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  StreamSubscription<AuthUser?>? _authSubscription;
  AuthUser? _user;

  SessionCubit({
    required this._authRepository,
    required this._profileRepository,
  }) : super(const SessionChecking()) {
    _watchAuth();
  }

  Future<void> retry() async {
    final user = _user;
    if (user != null) {
      await _loadProfile(user);
      return;
    }

    emit(const SessionChecking());

    await _authSubscription?.cancel();

    _watchAuth();
  }

  void applyProfileUpdate(UserProfile profile) {
    final user = _user;
    if (user == null || profile.id != user.id) {
      return;
    }

    emit(SessionAuthenticated(user: user, profile: profile));
  }

  Future<void> signOut() => _authRepository.signOut();

  void _watchAuth() {
    try {
      _authSubscription = _authRepository
          .watchUser()
          .distinct((previous, next) => previous?.id == next?.id)
          .listen(_onUserChanged, onError: _onAuthError);
    } catch (error, stackTrace) {
      _onAuthError(error, stackTrace);
    }
  }

  void _onUserChanged(AuthUser? user) {
    _user = user;

    if (user == null) {
      emit(const SessionUnauthenticated());
      return;
    }

    unawaited(_loadProfile(user));
  }

  void _onAuthError(Object error, StackTrace stackTrace) {
    log.e('Session auth stream failed', error: error, stackTrace: stackTrace);

    if (_user != null) return;

    emit(
      SessionAuthFailure(
        code: error is AuthException ? error.code : AuthExceptionCode.unknown,
      ),
    );
  }

  Future<void> _loadProfile(AuthUser user) async {
    emit(const SessionChecking());

    try {
      final profile = await _profileRepository.getProfile(user.id);

      if (profile == null) {
        emit(
          SessionProfileFailure(
            user: user,
            code: ProfileExceptionCode.notFound,
          ),
        );
      } else {
        emit(SessionAuthenticated(user: user, profile: profile));
      }
    } on ProfileException catch (exception) {
      emit(SessionProfileFailure(user: user, code: exception.code));
    } catch (error, stackTrace) {
      log.e(
        'Session profile load failed',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        SessionProfileFailure(user: user, code: ProfileExceptionCode.unknown),
      );
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await super.close();
  }
}
