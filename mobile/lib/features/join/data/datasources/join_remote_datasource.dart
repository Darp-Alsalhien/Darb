import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/join_preview.dart';
import '../../domain/entities/join_role.dart';

abstract interface class JoinRemoteDatasource {
  Future<JoinPreview> preview({
    required JoinRole role,
    required String inviteCode,
  });

  Future<void> joinAsStudent({required String inviteCode});

  Future<void> joinAsTeacher({required String inviteCode});

  Future<void> joinAsParent({required String inviteCode});
}

final class JoinRemoteDatasourceImpl implements JoinRemoteDatasource {
  JoinRemoteDatasourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<JoinPreview> preview({
    required JoinRole role,
    required String inviteCode,
  }) async {
    final code = inviteCode.trim();
    switch (role) {
      case JoinRole.student:
        return _previewMember(code, 'STUDENT');
      case JoinRole.teacher:
        return _previewMember(code, 'TEACHER');
      case JoinRole.parent:
        return _previewParent(code);
    }
  }

  Future<JoinPreview> _previewMember(String code, String role) async {
    final path = '/api/v1/mosques/member-join/preview';
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {'code': code, 'role': role},
    );
    final data = _requireData(response.data, path);
    return JoinPreview(
      mosqueName: data['mosqueName']?.toString() ?? '',
      addressSummary: _addressSummary(data),
    );
  }

  Future<JoinPreview> _previewParent(String code) async {
    final path = '/api/v1/parent-students/join/preview';
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {'code': code},
    );
    final data = _requireData(response.data, path);
    return JoinPreview(
      mosqueName: data['mosqueName']?.toString() ?? '',
      studentName: data['studentName']?.toString(),
    );
  }

  String? _addressSummary(Map<String, dynamic> data) {
    final parts = [
      data['addressStreet'],
      data['addressHouseNumber'],
      data['addressCity'] ?? data['addressPostalCode'],
      data['addressCountry'],
    ]
        .map((e) => e?.toString().trim())
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  @override
  Future<void> joinAsStudent({required String inviteCode}) {
    return _postJoin('/api/v1/students/join', inviteCode);
  }

  @override
  Future<void> joinAsTeacher({required String inviteCode}) {
    return _postJoin('/api/v1/teachers/join', inviteCode);
  }

  @override
  Future<void> joinAsParent({required String inviteCode}) {
    return _postJoin('/api/v1/parent-students/join', inviteCode);
  }

  Future<void> _postJoin(String path, String inviteCode) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      path,
      data: {'inviteCode': inviteCode},
    );
    _ensureSuccess(response.data, path);
  }

  Map<String, dynamic> _requireData(Map<String, dynamic>? raw, String path) {
    if (raw == null) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        message: 'Empty preview response',
      );
    }
    final envelope = ApiResponse<Map<String, dynamic>>.fromJson(
      raw,
      (Object? json) => json! as Map<String, dynamic>,
    );
    final data = envelope.data;
    if (!envelope.success || data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        message: envelope.message,
      );
    }
    return data;
  }

  void _ensureSuccess(Map<String, dynamic>? raw, String path) {
    if (raw == null) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        message: 'Empty join response',
      );
    }
    final envelope = ApiResponse<Object?>.fromJson(
      raw,
      (Object? json) => json,
    );
    if (!envelope.success) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        message: envelope.message,
      );
    }
  }
}
