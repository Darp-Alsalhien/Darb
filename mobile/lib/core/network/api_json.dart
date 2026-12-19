import 'package:dio/dio.dart';

import '../error/failure.dart';
import 'api_response.dart';

Failure mapDioFailure(DioException e) {
  final status = e.response?.statusCode;
  final data = e.response?.data;
  String? apiMessage;
  if (data is Map && data['message'] is String) {
    apiMessage = data['message'] as String;
  }
  if (status == 401 || status == 403) {
    return AuthFailure(apiMessage ?? e.message ?? 'Forbidden');
  }
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout) {
    return const NetworkFailure();
  }
  return ServerFailure(apiMessage ?? e.message ?? 'Server error');
}

Map<String, dynamic> requireEnvelopeMap(
  Map<String, dynamic>? raw, {
  String emptyMessage = 'Empty response',
}) {
  if (raw == null) {
    throw ServerFailure(emptyMessage);
  }
  final envelope = ApiResponse<Object?>.fromJson(raw, (Object? json) => json);
  if (!envelope.success) {
    throw ServerFailure(envelope.message);
  }
  return raw;
}

Object? envelopeData(Map<String, dynamic>? raw) {
  requireEnvelopeMap(raw);
  final envelope = ApiResponse<Object?>.fromJson(raw!, (Object? json) => json);
  return envelope.data;
}

List<Map<String, dynamic>> parseMapList(Map<String, dynamic>? raw) {
  final data = envelopeData(raw);
  if (data == null) return const [];
  if (data is List) {
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  }
  if (data is Map) {
    final map = Map<String, dynamic>.from(data);
    final content = map['content'];
    if (content is List) {
      return content
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false);
    }
    return [map];
  }
  return const [];
}

Map<String, dynamic> parseMap(Map<String, dynamic>? raw) {
  final data = envelopeData(raw);
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const ServerFailure('Expected object payload');
}

void ensureSuccess(Map<String, dynamic>? raw) {
  requireEnvelopeMap(raw);
}

bool pageIsLast(
  Map<String, dynamic>? raw, {
  required int itemCount,
  required int size,
}) {
  final data = envelopeData(raw);
  if (data is List) {
    return true;
  }
  if (data is Map && data['last'] is bool) {
    return data['last'] as bool;
  }
  return itemCount < size;
}
