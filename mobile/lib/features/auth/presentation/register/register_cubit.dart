import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/repositories/auth_repository.dart';

final class RegisterState {
  const RegisterState({
    this.submitting = false,
    this.success = false,
    this.errorMessage,
  });

  final bool submitting;
  final bool success;
  final String? errorMessage;

  RegisterState copyWith({
    bool? submitting,
    bool? success,
    String? errorMessage,
  }) {
    return RegisterState(
      submitting: submitting ?? this.submitting,
      success: success ?? this.success,
      errorMessage: errorMessage,
    );
  }
}

final class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(const RegisterState());

  final AuthRepository _repository;

  Future<void> submit({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? role,
    String? gender,
    String? dateOfBirth,
  }) async {
    emit(state.copyWith(submitting: true, success: false, errorMessage: null));
    try {
      await _repository.register(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
        phone: phone?.trim(),
        role: role,
        gender: gender,
        dateOfBirth: dateOfBirth?.trim(),
      );
      emit(state.copyWith(submitting: false, success: true, errorMessage: null));
    } on Failure catch (e) {
      emit(
        state.copyWith(
          submitting: false,
          success: false,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          submitting: false,
          success: false,
          errorMessage: AppL10n.text(
            (l10n) => l10n.couldNotRegister,
            'Could not register',
          ),
        ),
      );
    }
  }
}
