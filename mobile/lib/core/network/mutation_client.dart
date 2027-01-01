import 'package:dio/dio.dart';

import 'api_client.dart';
import 'api_json.dart';
import 'audit_reason.dart';
import 'all_pages.dart';

/// Thin authenticated mutation helper used by remaining feature slices.
///
/// `auditReason` belongs to the one request it is passed to; see
/// [askAuditReason].
final class MutationClient {
  MutationClient(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>?> post(
    String path, [
    Map<String, dynamic>? body,
    String? auditReason,
  ]) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: _withReason(body, auditReason),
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
    String? auditReason,
  ]) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        path,
        data: _withReason(body, auditReason),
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

  Future<void> delete(String path, [String? auditReason]) async {
    try {
      final response = await _client.dio.delete<Map<String, dynamic>>(
        path,
        options: auditReason == null
            ? null
            : Options(
                headers: {'X-Audit-Reason': auditReasonHeader(auditReason)},
              ),
      );
      if (response.data != null) {
        ensureSuccess(response.data);
      }
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Map<String, dynamic>? _withReason(
    Map<String, dynamic>? body,
    String? reason,
  ) => reason == null ? body : {...?body, 'auditReason': reason};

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
  }) => fetchAllPageMaps(_client.dio, path, query: query, size: size);
}
