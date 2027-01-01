import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_session_state.dart';

final class AuthSessionCubit extends Cubit<AuthSessionState> {
  AuthSessionCubit(this._repository) : super(const AuthSessionState.unknown());

  final AuthRepository _repository;
  var _generation = 0;

  Future<void> restore() async {
    final generation = ++_generation;
    final session = await _repository.restoreSession();
    if (isClosed || generation != _generation) return;
    if (session == null) {
      emit(const AuthSessionState.unauthenticated());
    } else {
      emit(AuthSessionState.authenticated(session));
    }
  }

  void onLoggedIn(AuthSession session) {
    _generation++;
    emit(AuthSessionState.authenticated(session));
  }

  Future<void> logout() async {
    final generation = ++_generation;
    await _repository.logout();
    if (isClosed || generation != _generation) return;
    emit(const AuthSessionState.unauthenticated());
  }

  bool get isAuthenticated => state is AuthSessionAuthenticated;
}
