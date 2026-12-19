import '../../../../app/nav/role_nav.dart';
import '../../../../core/error/failure.dart';
import '../../../workspace/domain/entities/workspace_profile.dart';
import '../../domain/entities/catalog_item.dart';
import '../../domain/repositories/resources_repository.dart';
import '../datasources/resources_remote_datasource.dart';

final class ResourcesRepositoryImpl implements ResourcesRepository {
  ResourcesRepositoryImpl(this._remote);

  final ResourcesRemoteDatasource _remote;

  @override
  Future<List<CatalogItem>> list({
    required AppDestination destination,
    WorkspaceProfile? profile,
    String? role,
    String? selectedStudentId,
    String? selectedMosqueId,
    String? selectedCircleId,
  }) async {
    try {
      return await _remote.list(
        destination: destination,
        profile: profile,
        role: role,
        selectedStudentId: selectedStudentId,
        selectedMosqueId: selectedMosqueId,
        selectedCircleId: selectedCircleId,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<CatalogItem> getById({
    required AppDestination destination,
    required String id,
    WorkspaceProfile? profile,
    String? role,
  }) async {
    try {
      return await _remote.getById(
        destination: destination,
        id: id,
        profile: profile,
        role: role,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
