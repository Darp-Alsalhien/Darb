import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/entities/excuse_input.dart';
import '../../domain/use_cases/submit_excuse_use_case.dart';
import 'submit_excuse_state.dart';

final class SubmitExcuseCubit extends Cubit<SubmitExcuseState> {
  SubmitExcuseCubit({
    required SubmitExcuseUseCase submitExcuseUseCase,
    required this.attendanceId,
  })  : _submitExcuseUseCase = submitExcuseUseCase,
        super(const SubmitExcuseState());

  final SubmitExcuseUseCase _submitExcuseUseCase;
  final String attendanceId;

  Future<void> submit({
    required String absenceReason,
    String? excuseDocumentUrl,
  }) async {
    emit(
      state.copyWith(
        submitting: true,
        success: false,
        errorMessage: null,
      ),
    );
    try {
      final reason = absenceReason.trim();
      final url = excuseDocumentUrl?.trim();
      await _submitExcuseUseCase(
        attendanceId,
        ExcuseInput(
          absenceReason: reason.isEmpty ? null : reason,
          excuseDocumentUrl: (url == null || url.isEmpty) ? null : url,
        ),
      );
      emit(state.copyWith(submitting: false, success: true));
    } on Failure catch (f) {
      emit(state.copyWith(submitting: false, errorMessage: f.message));
    } catch (_) {
      emit(
        state.copyWith(
          submitting: false,
          errorMessage: AppL10n.text(
            (l10n) => l10n.couldNotSubmitExcuse,
            'Could not submit excuse',
          ),
        ),
      );
    }
  }
}
