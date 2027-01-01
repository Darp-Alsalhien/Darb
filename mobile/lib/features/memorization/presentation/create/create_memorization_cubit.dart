import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/entities/memorization_session.dart';
import '../../domain/use_cases/create_memorization_use_case.dart';
import 'create_memorization_state.dart';

final class CreateMemorizationCubit extends Cubit<CreateMemorizationState> {
  CreateMemorizationCubit(this._createMemorization)
      : super(const CreateMemorizationState());

  final CreateMemorizationUseCase _createMemorization;

  Future<void> submit({
    required String studentId,
    required String circleId,
    required String teacherId,
    required int surahNumber,
    required int ayahFrom,
    required int ayahTo,
    required String sessionDate,
    RecitationGrade? grade,
    int? tajweedScore,
    String? teacherNotes,
    bool selfReport = false,
  }) async {
    emit(
      state.copyWith(
        submitting: true,
        success: false,
        errorMessage: null,
      ),
    );
    try {
      await _createMemorization(
        selfReport: selfReport,
        input: MemorizationCreateInput(
          studentId: studentId.trim(),
          circleId: circleId.trim(),
          teacherId: teacherId.trim(),
          surahNumber: surahNumber,
          ayahFrom: ayahFrom,
          ayahTo: ayahTo,
          sessionDate: sessionDate.trim(),
          grade: grade,
          tajweedScore: tajweedScore,
          teacherNotes: teacherNotes?.trim().isEmpty == true
              ? null
              : teacherNotes?.trim(),
        ),
      );
      emit(
        state.copyWith(
          submitting: false,
          success: true,
          errorMessage: null,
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
            (l10n) => l10n.couldNotCreateMemorization,
            'Could not create memorization session',
          ),
        ),
      );
    }
  }
}
