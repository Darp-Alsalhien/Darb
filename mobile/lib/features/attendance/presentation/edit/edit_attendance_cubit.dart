import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../../domain/use_cases/update_attendance_use_case.dart';

final class EditAttendanceState extends Equatable {
  const EditAttendanceState({
    this.submitting = false,
    this.success = false,
    this.errorMessage,
  });

  final bool submitting;
  final bool success;
  final String? errorMessage;

  @override
  List<Object?> get props => [submitting, success, errorMessage];
}

final class EditAttendanceCubit extends Cubit<EditAttendanceState> {
  EditAttendanceCubit({
    required UpdateAttendanceUseCase updateAttendanceUseCase,
    required this.attendanceId,
  })  : _update = updateAttendanceUseCase,
        super(const EditAttendanceState());

  final UpdateAttendanceUseCase _update;
  final String attendanceId;

  Future<void> submit({
    required String status,
    String? actualCheckIn,
    int? minutesLate,
    String? absenceReason,
    String? auditReason,
  }) async {
    emit(const EditAttendanceState(submitting: true));
    try {
      await _update(
        attendanceId,
        AttendanceUpdateInput(
          status: status,
          actualCheckIn: actualCheckIn,
          minutesLate: minutesLate,
          absenceReason: absenceReason,
          auditReason: auditReason,
        ),
      );
      emit(const EditAttendanceState(success: true));
    } on Failure catch (f) {
      emit(EditAttendanceState(errorMessage: f.message));
    } catch (_) {
      emit(EditAttendanceState(
        errorMessage: AppL10n.text(
          (l10n) => l10n.couldNotUpdate,
          'Could not update',
        ),
      ));
    }
  }
}
