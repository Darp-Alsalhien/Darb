import '../entities/attendance_create_input.dart';
import '../repositories/attendance_repository.dart';

final class CreateAttendanceUseCase {
  const CreateAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(AttendanceCreateInput input) {
    return _repository.create(input);
  }
}
