import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/repositories/auth_repository.dart';

final class ChangePasswordState {
  const ChangePasswordState({
    this.submitting = false,
    this.success = false,
    this.errorMessage,
  });

  final bool submitting;
  final bool success;
  final String? errorMessage;

  ChangePasswordState copyWith({
    bool? submitting,
    bool? success,
    String? errorMessage,
  }) {
    return ChangePasswordState(
      submitting: submitting ?? this.submitting,
      success: success ?? this.success,
      errorMessage: errorMessage,
    );
  }
}

final class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._repository) : super(const ChangePasswordState());

  final AuthRepository _repository;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(state.copyWith(submitting: true, success: false, errorMessage: null));
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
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
            (l10n) => l10n.couldNotChangePassword,
            'Could not change password',
          ),
        ),
      );
    }
  }
}
