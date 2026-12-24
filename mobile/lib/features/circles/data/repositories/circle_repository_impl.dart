import '../../../../core/error/failure.dart';
import '../../domain/entities/circle_create_input.dart';
import '../../domain/repositories/circle_repository.dart';
import '../datasources/circle_remote_datasource.dart';

final class CircleRepositoryImpl implements CircleRepository {
  CircleRepositoryImpl(this._remote);

  final CircleRemoteDatasource _remote;

  @override
  Future<void> create({required CircleCreateInput input}) async {
    try {
      await _remote.create(input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
