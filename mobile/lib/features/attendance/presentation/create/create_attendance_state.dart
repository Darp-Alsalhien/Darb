import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_attendance_state.freezed.dart';

@freezed
abstract class CreateAttendanceState with _$CreateAttendanceState {
  const factory CreateAttendanceState({
    @Default(false) bool submitting,
    @Default(false) bool success,
    String? errorMessage,
  }) = _CreateAttendanceState;
}
