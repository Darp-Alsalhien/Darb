import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/api_json.dart';
import '../../domain/entities/join_preview.dart';
import '../../domain/entities/join_role.dart';
import '../../domain/repositories/join_repository.dart';
import '../datasources/join_remote_datasource.dart';

final class JoinRepositoryImpl implements JoinRepository {
  JoinRepositoryImpl(this._remote);

  final JoinRemoteDatasource _remote;

  @override
  Future<JoinPreview> preview({
    required JoinRole role,
    required String inviteCode,
  }) {
    return _guardValue(
      () => _remote.preview(role: role, inviteCode: inviteCode),
    );
  }

  @override
  Future<void> joinAsStudent({required String inviteCode}) {
    return _guard(() => _remote.joinAsStudent(inviteCode: inviteCode));
  }

  @override
  Future<void> joinAsTeacher({required String inviteCode}) {
    return _guard(() => _remote.joinAsTeacher(inviteCode: inviteCode));
  }

  @override
  Future<void> joinAsParent({required String inviteCode}) {
    return _guard(() => _remote.joinAsParent(inviteCode: inviteCode));
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  Future<T> _guardValue<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
