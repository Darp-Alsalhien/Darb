import 'dart:typed_data';

import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/storage/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokenStore implements TokenStore {
  _MemoryTokenStore({this.access, this.refresh});

  String? access;
  String? refresh;

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }
}

class _UnauthorizedAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{"success":false}',
      401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('failed refresh notifies the session that auth expired', () async {
    final tokens = _MemoryTokenStore(access: 'old', refresh: 'refresh');
    var expired = false;
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1'))
      ..httpClientAdapter = _UnauthorizedAdapter();
    final client = ApiClient(
      tokenStore: tokens,
      refreshTokens: (_) async => null,
      dio: dio,
      onSessionExpired: () => expired = true,
    );

    await expectLater(
      client.dio.get<void>('/api/v1/users/me'),
      throwsA(isA<DioException>()),
    );
    expect(expired, isTrue);
    expect(tokens.access, isNull);
  });
}
