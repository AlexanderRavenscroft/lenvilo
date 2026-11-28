import 'dart:async';

import 'package:admin/features/auth/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Session, User;

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  late final StreamSubscription<Session?> _authChanges;
  StreamSubscription<AuthState>? _accessCheck;

  AuthCubit(this._authRepository)
    : super(
        _authRepository.currentSession == null
            ? const AuthSignedOut()
            : const AuthChecking(),
      ) {
    _authChanges = _authRepository.watchAuthState().listen(
      _onAuthChanged,
      onError: (Object _) {
        unawaited(_accessCheck?.cancel());
        emit(
          _authRepository.currentSession == null
              ? const AuthSignedOut()
              : const AuthCheckFailed(),
        );
      },
    );
  }

  void _onAuthChanged(Session? session) {
    if (session?.accessToken != _authRepository.currentSession?.accessToken) {
      return;
    }

    unawaited(_accessCheck?.cancel());
    if (session == null) {
      emit(const AuthSignedOut());
      return;
    }

    emit(const AuthChecking());
    if (session.isExpired) return;

    final token = session.accessToken;
    _accessCheck = Stream.fromFuture(_verifyAccess(token)).listen((result) {
      if (token == _authRepository.currentSession?.accessToken) {
        emit(result);
      }
    });
  }

  Future<AuthState> _verifyAccess(String token) async {
    try {
      final user = await _authRepository.getAdminUser(token);
      return user == null ? const AuthAccessDenied() : AuthAuthorized(user);
    } catch (_) {
      return const AuthCheckFailed();
    }
  }

  Future<void> signOut() {
    return _authRepository.signOut();
  }

  @override
  Future<void> close() async {
    final cancelAccessCheck = _accessCheck?.cancel();
    await _authChanges.cancel();
    await cancelAccessCheck;
    await super.close();
  }
}
