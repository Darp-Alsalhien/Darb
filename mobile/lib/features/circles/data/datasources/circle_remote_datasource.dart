import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/circle_create_input.dart';
import '../circle_body_mapper.dart';

abstract interface class CircleRemoteDatasource {
  Future<void> create(CircleCreateInput input);
}

final class CircleRemoteDatasourceImpl implements CircleRemoteDatasource {
  CircleRemoteDatasourceImpl(this._client);

  final ApiClient _client;

  static const _base = '/api/v1/circles';

  @override
  Future<void> create(CircleCreateInput input) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        _base,
        data: circleCreateBody(input),
      );
      _ensureSuccess(response.data);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  void _ensureSuccess(Map<String, dynamic>? raw) {
    if (raw == null) {
      throw const ServerFailure('Empty circle response');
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
