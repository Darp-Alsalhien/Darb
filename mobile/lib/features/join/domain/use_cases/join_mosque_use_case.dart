import '../entities/join_preview.dart';
import '../entities/join_role.dart';
import '../repositories/join_repository.dart';

final class JoinMosqueUseCase {
  const JoinMosqueUseCase(this._repository);

  final JoinRepository _repository;

  Future<JoinPreview> preview({
    required JoinRole role,
    required String inviteCode,
  }) {
    return _repository.preview(
      role: role,
      inviteCode: inviteCode.trim(),
    );
  }

  Future<void> call({
    required JoinRole role,
    required String inviteCode,
  }) {
    final code = inviteCode.trim();
    return switch (role) {
      JoinRole.student => _repository.joinAsStudent(inviteCode: code),
      JoinRole.teacher => _repository.joinAsTeacher(inviteCode: code),
      JoinRole.parent => _repository.joinAsParent(inviteCode: code),
    };
  }
}
