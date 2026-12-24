import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'audit_reason.dart';

typedef RefreshTokens = Future<({String accessToken, String refreshToken})?>
    Function(String refreshToken);

typedef SessionExpired = void Function();

/// Dio client with Bearer auth + single-flight refresh on 401.
final class ApiClient {
  ApiClient({
    required TokenStore tokenStore,
    required RefreshTokens refreshTokens,
    String? baseUrl,
    Dio? dio,
    AuditReasonHolder? auditReasonHolder,
    SessionExpired? onSessionExpired,
  })  : _tokenStore = tokenStore,
        _refreshTokens = refreshTokens,
        _auditReasonHolder = auditReasonHolder,
        _onSessionExpired = onSessionExpired,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ??
                    const String.fromEnvironment(
                      'API_BASE_URL',
                      defaultValue: 'http://10.0.2.2:8089',
                    ),
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] == true) {
            return handler.next(options);
          }
          final token = await _tokenStore.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final auditReason = _auditReasonHolder?.reason?.trim();
          if (auditReason != null && auditReason.length >= 8) {
            options.headers['X-Audit-Reason'] = auditReason;
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final response = error.response;
          final request = error.requestOptions;
          if (response?.statusCode != 401 ||
              request.extra['skipAuth'] == true ||
              request.extra['retried'] == true) {
            return handler.next(error);
          }

          final refreshed = await _singleFlightRefresh();
          if (refreshed == null) {
            _onSessionExpired?.call();
            return handler.next(error);
          }

          final opts = request.copyWith(
            headers: {
              ...request.headers,
              'Authorization': 'Bearer ${refreshed.accessToken}',
            },
            extra: {...request.extra, 'retried': true},
          );
          try {
            final retry = await _dio.fetch<dynamic>(opts);
            return handler.resolve(retry);
          } on DioException catch (e) {
            return handler.next(e);
          }
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStore _tokenStore;
  final RefreshTokens _refreshTokens;
  final AuditReasonHolder? _auditReasonHolder;
  final SessionExpired? _onSessionExpired;
  Future<({String accessToken, String refreshToken})?>? _refreshInFlight;

  Dio get dio => _dio;

  Future<({String accessToken, String refreshToken})?>
      _singleFlightRefresh() {
    return _refreshInFlight ??= () async {
      try {
        final refresh = await _tokenStore.readRefreshToken();
        if (refresh == null || refresh.isEmpty) {
          await _tokenStore.clear();
          return null;
        }
        final pair = await _refreshTokens(refresh);
        if (pair == null) {
          await _tokenStore.clear();
          return null;
        }
        await _tokenStore.saveTokens(
          accessToken: pair.accessToken,
          refreshToken: pair.refreshToken,
        );
        return pair;
      } finally {
        _refreshInFlight = null;
      }
    }();
  }
}
