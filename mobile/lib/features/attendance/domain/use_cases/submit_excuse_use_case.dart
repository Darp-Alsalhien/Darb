import '../entities/excuse_input.dart';
import '../repositories/attendance_repository.dart';

final class SubmitExcuseUseCase {
  const SubmitExcuseUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(String id, ExcuseInput input) {
    return _repository.submitExcuse(id, input);
  }
}
