import '../../../../core/error/failure.dart';
import '../../domain/entities/memorization_session.dart';
import '../../domain/repositories/memorization_repository.dart';
import '../datasources/memorization_remote_datasource.dart';

final class MemorizationRepositoryImpl implements MemorizationRepository {
  MemorizationRepositoryImpl(this._remote);

  final MemorizationRemoteDatasource _remote;

  @override
  Future<void> create({required MemorizationCreateInput input}) async {
    try {
      await _remote.create(input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<void> createOwn({required MemorizationCreateInput input}) async {
    try {
      await _remote.createOwn(input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<void> update({
    required String id,
    required MemorizationUpdateInput input,
  }) async {
    try {
      await _remote.update(id, input);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
