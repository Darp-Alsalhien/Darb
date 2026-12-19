import 'package:dio/dio.dart';

import 'api_client.dart';
import 'api_json.dart';

/// Thin authenticated mutation helper used by remaining feature slices.
final class MutationClient {
  MutationClient(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>?> post(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: body,
      );
      if (response.data == null) return null;
      final data = envelopeData(response.data);
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return null;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<Map<String, dynamic>?> put(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        path,
        data: body,
      );
      if (response.data == null) return null;
      final data = envelopeData(response.data);
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return null;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<void> delete(String path) async {
    try {
      final response = await _client.dio.delete<Map<String, dynamic>>(path);
      if (response.data != null) {
        ensureSuccess(response.data);
      }
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<Map<String, dynamic>> getMap(String path) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(path);
      return parseMap(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<List<Map<String, dynamic>>> getList(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query ?? const {'page': 0, 'size': 50},
      );
      return parseMapList(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<List<Map<String, dynamic>>> getListAll(
    String path, {
    Map<String, dynamic>? query,
    int size = 100,
  }) async {
    try {
      final all = <Map<String, dynamic>>[];
      var page = 0;
      while (page < 50) {
        final response = await _client.dio.get<Map<String, dynamic>>(
          path,
          queryParameters: {
            ...?query,
            'page': page,
            'size': size,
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
}
