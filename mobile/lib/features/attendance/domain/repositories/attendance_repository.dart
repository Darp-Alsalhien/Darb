import '../entities/attendance_create_input.dart';
import '../entities/excuse_input.dart';

abstract interface class AttendanceRepository {
  Future<void> create(AttendanceCreateInput input);

  Future<void> update(String id, AttendanceUpdateInput input);

  Future<void> submitExcuse(String id, ExcuseInput input);
}
