import '../entities/memorization_session.dart';
import '../repositories/memorization_repository.dart';

final class UpdateMemorizationUseCase {
  const UpdateMemorizationUseCase(this._repository);

  final MemorizationRepository _repository;

  Future<void> call({
    required String id,
    required MemorizationUpdateInput input,
  }) {
    return _repository.update(id: id, input: input);
  }
}
