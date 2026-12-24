import '../../../../core/error/failure.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../../domain/entities/excuse_input.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

final class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._remote);

  final AttendanceRemoteDatasource _remote;

  @override
  Future<void> create(AttendanceCreateInput input) async {
    try {
      await _remote.create(input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<void> update(String id, AttendanceUpdateInput input) async {
    try {
      await _remote.update(id, input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<void> submitExcuse(String id, ExcuseInput input) async {
    try {
      await _remote.submitExcuse(id, input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
