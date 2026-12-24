import '../entities/join_preview.dart';
import '../entities/join_role.dart';

abstract interface class JoinRepository {
  Future<JoinPreview> preview({
    required JoinRole role,
    required String inviteCode,
  });

  Future<void> joinAsStudent({required String inviteCode});

  Future<void> joinAsTeacher({required String inviteCode});

  Future<void> joinAsParent({required String inviteCode});
}
