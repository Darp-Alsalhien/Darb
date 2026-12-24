import '../../../../core/error/failure.dart';
import '../../domain/entities/lookup_option.dart';
import '../../domain/repositories/lookup_repository.dart';
import '../datasources/lookup_remote_datasource.dart';

final class LookupRepositoryImpl implements LookupRepository {
  LookupRepositoryImpl(this._remote);

  final LookupRemoteDatasource _remote;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<List<LookupOption>> students({String? mosqueId}) =>
      _guard(() => _remote.students(mosqueId: mosqueId));

  @override
  Future<List<LookupOption>> myChildren() => _guard(_remote.myChildren);

  @override
  Future<List<LookupOption>> teachers({String? mosqueId}) =>
      _guard(() => _remote.teachers(mosqueId: mosqueId));

  @override
  Future<List<LookupOption>> circles({String? mosqueId}) =>
      _guard(() => _remote.circles(mosqueId: mosqueId));

  @override
  Future<List<LookupOption>> enrollments({
    String? circleId,
    String? studentId,
    String? mosqueId,
  }) =>
      _guard(
        () => _remote.enrollments(
          circleId: circleId,
          studentId: studentId,
          mosqueId: mosqueId,
        ),
      );

  @override
  Future<List<LookupOption>> mosques() => _guard(_remote.mosques);

  @override
  Future<List<LookupOption>> searchUsers(String query) =>
      _guard(() => _remote.searchUsers(query));

  @override
  Future<List<LookupOption>> parentStudents() => _guard(_remote.parentStudents);
}
