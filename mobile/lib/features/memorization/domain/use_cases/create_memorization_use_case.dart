import '../entities/memorization_session.dart';
import '../repositories/memorization_repository.dart';

final class CreateMemorizationUseCase {
  const CreateMemorizationUseCase(this._repository);

  final MemorizationRepository _repository;

  /// [selfReport] is a student logging their own recitation.
  Future<void> call({
    required MemorizationCreateInput input,
    bool selfReport = false,
  }) {
    return selfReport
        ? _repository.createOwn(input: input)
        : _repository.create(input: input);
  }
}
