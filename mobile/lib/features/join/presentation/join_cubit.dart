import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/l10n/app_l10n.dart';
import '../domain/entities/join_role.dart';
import '../domain/use_cases/join_mosque_use_case.dart';
import 'join_state.dart';

final class JoinCubit extends Cubit<JoinState> {
  JoinCubit(this._joinMosque) : super(const JoinState());

  final JoinMosqueUseCase _joinMosque;

  void reset() => emit(const JoinState());

  void setInviteCode(String value) {
    emit(
      state.copyWith(
        inviteCode: value,
        success: false,
        previewLabel: null,
        errorMessage: null,
      ),
    );
  }

  void setRole(JoinRole role) {
    emit(
      state.copyWith(
        role: role,
        success: false,
        previewLabel: null,
        errorMessage: null,
      ),
    );
  }

  Future<void> preview() async {
    final code = state.inviteCode.trim();
    if (code.isEmpty) {
      emit(state.copyWith(
        errorMessage: AppL10n.text(
          (l10n) => l10n.joinMosqueInviteRequired,
          'Invite code is required',
        ),
      ));
      return;
    }

    emit(
      state.copyWith(
        previewing: true,
        errorMessage: null,
        previewLabel: null,
      ),
    );

    try {
      final result = await _joinMosque.preview(
        role: state.role,
        inviteCode: code,
      );
      emit(
        state.copyWith(
          previewing: false,
          previewLabel: result.displayLabel,
        ),
      );
    } on Failure catch (f) {
      emit(
        state.copyWith(
          previewing: false,
          previewLabel: null,
          errorMessage: f.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          previewing: false,
          previewLabel: null,
          errorMessage: AppL10n.text(
            (l10n) => l10n.couldNotPreviewInvite,
            'Could not preview invite',
          ),
        ),
      );
    }
  }

  Future<void> submit({String? inviteCode}) async {
    final code = (inviteCode ?? state.inviteCode).trim();
    if (inviteCode != null && inviteCode.trim() != state.inviteCode.trim()) {
      emit(state.copyWith(inviteCode: inviteCode.trim()));
    }
    if (code.isEmpty) {
      emit(state.copyWith(
        errorMessage: AppL10n.text(
          (l10n) => l10n.joinMosqueInviteRequired,
          'Invite code is required',
        ),
      ));
      return;
    }

    emit(
      state.copyWith(
        submitting: true,
        success: false,
        errorMessage: null,
      ),
    );

    try {
      await _joinMosque(role: state.role, inviteCode: code);
      emit(
        state.copyWith(
          submitting: false,
          success: true,
        ),
      );
    } on Failure catch (f) {
      emit(
        state.copyWith(
          submitting: false,
          success: false,
          errorMessage: f.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          submitting: false,
          success: false,
          errorMessage: AppL10n.text(
            (l10n) => l10n.couldNotJoin,
            'Could not join',
          ),
        ),
      );
    }
  }
}
