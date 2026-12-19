import '../entities/workspace_profile.dart';

abstract interface class WorkspaceRepository {
  Future<WorkspaceProfile?> getProfile();
}
