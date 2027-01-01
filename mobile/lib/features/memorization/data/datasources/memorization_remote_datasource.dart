import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/memorization_session.dart';
import '../dto/memorization_dto.dart';

abstract interface class MemorizationRemoteDatasource {
  Future<MemorizationSessionDto> create(MemorizationCreateInput input);

  Future<MemorizationSessionDto> createOwn(MemorizationCreateInput input);

  Future<MemorizationSessionDto> update(
    String id,
    MemorizationUpdateInput input,
  );
}

final class MemorizationRemoteDatasourceImpl
    implements MemorizationRemoteDatasource {
  MemorizationRemoteDatasourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<MemorizationSessionDto> create(MemorizationCreateInput input) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/memorization',
        data: memorizationCreateBody(input),
      );
      return _parseEnvelope(response.data);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<MemorizationSessionDto> createOwn(
    MemorizationCreateInput input,
  ) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/memorization/me',
        data: memorizationSelfReportBody(input),
      );
      return _parseEnvelope(response.data);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<MemorizationSessionDto> update(
    String id,
    MemorizationUpdateInput input,
  ) async {
    try {
      final response = await _apiClient.dio.put<Map<String, dynamic>>(
        '/api/v1/memorization/$id',
        data: memorizationUpdateBody(input),
      );
      return _parseEnvelope(response.data);
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  MemorizationSessionDto _parseEnvelope(Map<String, dynamic>? raw) {
    if (raw == null) {
      throw const ServerFailure('Empty memorization response');
    }
    final envelope = ApiResponse<MemorizationSessionDto>.fromJson(
      raw,
      (Object? json) =>
          MemorizationSessionDto.fromJson(json! as Map<String, dynamic>),
    );
    final data = envelope.data;
    if (!envelope.success || data == null) {
      throw ServerFailure(envelope.message);
    }
    return data;
  }
}
