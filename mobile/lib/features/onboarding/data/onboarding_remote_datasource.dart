import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_json.dart';

final class OnboardingRemoteDatasource {
  OnboardingRemoteDatasource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> onboardMosque(Map<String, dynamic> body) async {
    return _postMap('/api/v1/mosques/onboard', body);
  }

  Future<Map<String, dynamic>> previewAdminJoin(String code) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/api/v1/mosques/join/preview',
        queryParameters: {'code': code},
      );
      return parseMap(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<Map<String, dynamic>> joinMosqueAsAdmin(String inviteCode) async {
    return _postMap('/api/v1/mosques/join', {'inviteCode': inviteCode});
  }

  Future<List<Map<String, dynamic>>> searchMosques({
    String? q,
    String? country,
    String? city,
  }) async {
    try {
      const size = 20;
      final all = <Map<String, dynamic>>[];
      var page = 0;
      while (page < 50) {
        final response = await _client.dio.get<Map<String, dynamic>>(
          '/api/v1/mosques/search',
          queryParameters: {
            'page': page,
            'size': size,
            if (q != null && q.isNotEmpty) 'q': q,
            if (country != null && country.isNotEmpty) 'country': country,
            if (city != null && city.isNotEmpty) 'city': city,
          },
        );
        final items = parseMapList(response.data);
        all.addAll(items);
        if (pageIsLast(response.data, itemCount: items.length, size: size)) {
          break;
        }
        page++;
      }
      return all;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<Map<String, dynamic>> requestJoin(String mosqueId) async {
    return _postMap('/api/v1/mosques/join-requests', {'mosqueId': mosqueId});
  }

  Future<void> cancelJoinRequest() async {
    try {
      final response = await _client.dio.delete<Map<String, dynamic>>(
        '/api/v1/mosques/join-requests/my',
      );
      ensureSuccess(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<Map<String, dynamic>> _postMap(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: body,
      );
      return parseMap(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }
}
