import '../entities/memorization_session.dart';
import '../repositories/memorization_repository.dart';

final class CreateMemorizationUseCase {
  const CreateMemorizationUseCase(this._repository);

  final MemorizationRepository _repository;

  Future<void> call({required MemorizationCreateInput input}) {
    return _repository.create(input: input);
  }
}
