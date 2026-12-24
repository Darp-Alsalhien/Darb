import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../../domain/entities/excuse_input.dart';
import '../attendance_body_mapper.dart';

abstract interface class AttendanceRemoteDatasource {
  Future<void> create(AttendanceCreateInput input);

  Future<void> update(String id, AttendanceUpdateInput input);

  Future<void> submitExcuse(String id, ExcuseInput input);
}

final class AttendanceRemoteDatasourceImpl
    implements AttendanceRemoteDatasource {
  AttendanceRemoteDatasourceImpl(this._client);

  final ApiClient _client;

  static const _base = '/api/v1/attendance';

  @override
  Future<void> create(AttendanceCreateInput input) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        _base,
        data: attendanceCreateBody(input),
      );
      _ensureSuccess(response.data, path: _base);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  @override
  Future<void> update(String id, AttendanceUpdateInput input) async {
    final path = '$_base/$id';
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        path,
        data: attendanceUpdateBody(input),
      );
      _ensureSuccess(response.data, path: path);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  @override
  Future<void> submitExcuse(String id, ExcuseInput input) async {
    final path = '$_base/$id/excuse';
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: excuseBody(input),
      );
      _ensureSuccess(response.data, path: path);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  void _ensureSuccess(Map<String, dynamic>? raw, {required String path}) {
    if (raw == null) {
      throw const ServerFailure('Empty response');
    }
    final envelope = ApiResponse<Object?>.fromJson(
      raw,
      (Object? json) => json,
    );
    if (!envelope.success) {
      throw ServerFailure(envelope.message);
    }
  }
}
