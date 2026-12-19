import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../dto/auth_dto.dart';

abstract interface class AuthRemoteDatasource {
  Future<AuthResponseDto> login({
    required String email,
    required String password,
  });

  Future<AuthResponseDto> refresh(String refreshToken);

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? role,
    String? gender,
    String? dateOfBirth,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

final class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  AuthRemoteDatasourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
      options: Options(extra: {'skipAuth': true}),
    );
    return _parseAuthEnvelope(response.data);
  }

  @override
  Future<AuthResponseDto> refresh(String refreshToken) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/api/v1/auth/refresh',
      data: {'refreshToken': refreshToken},
      options: Options(extra: {'skipAuth': true}),
    );
    return _parseAuthEnvelope(response.data);
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? role,
    String? gender,
    String? dateOfBirth,
  }) async {
    await _apiClient.dio.post<void>(
      '/api/v1/auth/register',
      data: {
        'fullName': fullName,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (role != null && role.isNotEmpty) 'role': role,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        if (dateOfBirth != null && dateOfBirth.isNotEmpty)
          'dateOfBirth': dateOfBirth,
      },
      options: Options(extra: {'skipAuth': true}),
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _apiClient.dio.post<Map<String, dynamic>>(
      '/api/v1/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  AuthResponseDto _parseAuthEnvelope(Map<String, dynamic>? raw) {
    if (raw == null) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/v1/auth'),
        message: 'Empty auth response',
      );
    }
    final envelope = ApiResponse<AuthResponseDto>.fromJson(
      raw,
      (Object? json) =>
          AuthResponseDto.fromJson(json! as Map<String, dynamic>),
    );
    final data = envelope.data;
    if (!envelope.success || data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/v1/auth'),
        message: envelope.message,
      );
    }
    return data;
  }
}
