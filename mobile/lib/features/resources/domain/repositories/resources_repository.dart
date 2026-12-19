import '../../../../app/nav/role_nav.dart';
import '../../../workspace/domain/entities/workspace_profile.dart';
import '../entities/catalog_item.dart';

abstract interface class ResourcesRepository {
  Future<List<CatalogItem>> list({
    required AppDestination destination,
    WorkspaceProfile? profile,
    String? role,
    String? selectedStudentId,
    String? selectedMosqueId,
    String? selectedCircleId,
  });

  Future<CatalogItem> getById({
    required AppDestination destination,
    required String id,
    WorkspaceProfile? profile,
    String? role,
  });
}
