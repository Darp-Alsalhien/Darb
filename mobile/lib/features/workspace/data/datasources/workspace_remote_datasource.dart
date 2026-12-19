import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/workspace_profile.dart';

abstract interface class WorkspaceRemoteDatasource {
  Future<WorkspaceProfile?> getProfile();
}

final class WorkspaceRemoteDatasourceImpl implements WorkspaceRemoteDatasource {
  WorkspaceRemoteDatasourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<WorkspaceProfile?> getProfile() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/api/v1/me/profile',
      );
      final raw = response.data;
      if (raw == null) return null;
      final envelope = ApiResponse<Map<String, dynamic>>.fromJson(
        raw,
        (Object? json) => json! as Map<String, dynamic>,
      );
      final data = envelope.data;
      if (!envelope.success || data == null) return null;
      return WorkspaceProfile(
        profileId: '${data['profileId'] ?? ''}',
        mosqueId: data['mosqueId']?.toString(),
        teacherId: data['teacherId']?.toString(),
        studentId: data['studentId']?.toString(),
        parentStudentIds: (data['parentStudentIds'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        membershipStatus: data['membershipStatus']?.toString(),
        mosqueName: data['mosqueName']?.toString(),
        pendingMosqueName: data['pendingMosqueName']?.toString(),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw mapDioFailure(e);
    }
  }
}
