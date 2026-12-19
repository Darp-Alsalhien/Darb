import '../entities/attendance_create_input.dart';
import '../repositories/attendance_repository.dart';

final class UpdateAttendanceUseCase {
  const UpdateAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(String id, AttendanceUpdateInput input) {
    return _repository.update(id, input);
  }
}
