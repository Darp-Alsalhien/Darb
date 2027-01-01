import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';

abstract interface class JourneyRemoteDatasource {
  Future<Map<String, dynamic>> journey(String studentId);

  Future<void> chooseWorld(String world);

  Future<Map<String, dynamic>> leaderboard(
    String circleId, {
    String? studentId,
  });

  Future<List<Map<String, dynamic>>> encouragements(String studentId);

  Future<Map<String, dynamic>> sendEncouragement(String studentId, String code);
}

/// Throws the [Failure] subtypes of [mapDioFailure].
final class JourneyRemoteDatasourceImpl implements JourneyRemoteDatasource {
  JourneyRemoteDatasourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, dynamic>> journey(String studentId) => _guard(() async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/journey/student/$studentId',
    );
    return parseMap(response.data);
  });

  @override
  Future<void> chooseWorld(String world) => _guard(() async {
    final response = await _client.dio.put<Map<String, dynamic>>(
      '/api/v1/journey/me/world',
      data: {'world': world},
    );
    ensureSuccess(response.data);
  });

  @override
  Future<Map<String, dynamic>> leaderboard(
    String circleId, {
    String? studentId,
  }) => _guard(() async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/journey/circle/$circleId/leaderboard',
      queryParameters: {'studentId': ?studentId},
    );
    return parseMap(response.data);
  });

  @override
  Future<List<Map<String, dynamic>>> encouragements(String studentId) =>
      _guard(() async {
        final response = await _client.dio.get<Map<String, dynamic>>(
          '/api/v1/encouragements/student/$studentId',
        );
        return parseMapList(response.data);
      });

  @override
  Future<Map<String, dynamic>> sendEncouragement(
    String studentId,
    String code,
  ) => _guard(() async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/api/v1/encouragements',
      data: {'studentId': studentId, 'code': code},
    );
    return parseMap(response.data);
  });

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }
}
