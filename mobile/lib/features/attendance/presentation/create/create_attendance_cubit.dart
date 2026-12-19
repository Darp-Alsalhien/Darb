import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../../domain/use_cases/create_attendance_use_case.dart';
import 'create_attendance_state.dart';

final class CreateAttendanceCubit extends Cubit<CreateAttendanceState> {
  CreateAttendanceCubit({
    required CreateAttendanceUseCase createAttendanceUseCase,
  })  : _createAttendanceUseCase = createAttendanceUseCase,
        super(const CreateAttendanceState());

  final CreateAttendanceUseCase _createAttendanceUseCase;

  Future<void> submit({
    required String enrollmentId,
    required String circleId,
    required String sessionDate,
    required String status,
    String? scheduledStart,
    String? actualCheckIn,
    int? minutesLate,
    String? absenceReason,
  }) async {
    emit(
      state.copyWith(
        submitting: true,
        success: false,
        errorMessage: null,
      ),
    );
    try {
      await _createAttendanceUseCase(
        AttendanceCreateInput(
          enrollmentId: enrollmentId.trim(),
          circleId: circleId.trim(),
          sessionDate: sessionDate.trim(),
          status: status,
          scheduledStart: _emptyToNull(scheduledStart),
          actualCheckIn: _emptyToNull(actualCheckIn),
          minutesLate: minutesLate,
          absenceReason: _emptyToNull(absenceReason),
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
            (l10n) => l10n.couldNotRecordAttendance,
            'Could not record attendance',
          ),
        ),
      );
    }
  }

  static String? _emptyToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
