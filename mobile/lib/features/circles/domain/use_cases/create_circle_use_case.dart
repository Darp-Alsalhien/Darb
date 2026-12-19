import '../entities/circle_create_input.dart';
import '../repositories/circle_repository.dart';

final class CreateCircleUseCase {
  const CreateCircleUseCase(this._repository);

  final CircleRepository _repository;

  Future<void> call({required CircleCreateInput input}) {
    return _repository.create(input: input);
  }
}
