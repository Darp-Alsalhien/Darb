import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/use_cases/login_use_case.dart';
import '../session/auth_session_cubit.dart';
import 'login_state.dart';

final class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required LoginUseCase loginUseCase,
    required AuthSessionCubit sessionCubit,
  })  : _loginUseCase = loginUseCase,
        _sessionCubit = sessionCubit,
        super(const LoginState());

  final LoginUseCase _loginUseCase;
  final AuthSessionCubit _sessionCubit;

  Future<void> submit({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(submitting: true, errorMessage: null));
    try {
      final session = await _loginUseCase(
        email: email.trim(),
        password: password,
      );
      _sessionCubit.onLoggedIn(session);
      emit(state.copyWith(submitting: false));
    } on Failure catch (f) {
      emit(state.copyWith(submitting: false, errorMessage: f.message));
    } catch (_) {
      emit(
        state.copyWith(
          submitting: false,
          errorMessage: AppL10n.text((l10n) => l10n.loginFailed, 'Could not sign in'),
        ),
      );
    }
  }
}
