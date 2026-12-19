import '../../../../core/error/failure.dart';
import '../../domain/entities/workspace_profile.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/workspace_remote_datasource.dart';

final class WorkspaceRepositoryImpl implements WorkspaceRepository {
  WorkspaceRepositoryImpl(this._remote);

  final WorkspaceRemoteDatasource _remote;

  @override
  Future<WorkspaceProfile?> getProfile() async {
    try {
      return await _remote.getProfile();
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
