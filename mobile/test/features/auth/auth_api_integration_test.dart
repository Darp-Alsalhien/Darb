import 'dart:math';

import 'package:dio/dio.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/storage/token_store.dart';
import 'package:darb_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:darb_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:darb_mobile/features/auth/data/session_cache.dart';
import 'package:flutter_test/flutter_test.dart';

/// Live API smoke against local Spring Boot.
/// Skip automatically when the API is unreachable.
void main() {
  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8089',
  );

  late final Dio probe = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 3),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  setUpAll(() async {
    try {
      await probe.post<dynamic>(
        '/api/v1/auth/login',
        data: {'email': 'x@y.z', 'password': 'nope-nope'},
        options: Options(
          validateStatus: (s) => s != null && s < 500,
        ),
      );
    } catch (_) {
      // ignore — handled below
    }
  });

  test('login + refresh against live API', () async {
    final reachable = await _isApiUp(probe);
    if (!reachable) {
      // ignore: avoid_print
      print('SKIP: API not reachable at $baseUrl');
      return;
    }

    final email =
        'mobile.e0.${DateTime.now().millisecondsSinceEpoch}.${Random().nextInt(9999)}@darb.test';
    const password = 'P@ssw0rd1!';

    final reg = await probe.post<dynamic>(
      '/api/v1/auth/register',
      data: {
        'email': email,
        'password': password,
        'fullName': 'Mobile E0',
        'role': 'student',
        'gender': 'MALE',
      },
      options: Options(validateStatus: (s) => s == 201),
    );
    expect(reg.statusCode, 201);

    final store = _MemoryTokenStore();
    final sessions = MemorySessionCache();
    final client = ApiClient(
      tokenStore: store,
      baseUrl: baseUrl,
      refreshTokens: (refreshToken) async {
        final ds = AuthRemoteDatasourceImpl(
          ApiClient(
            tokenStore: store,
            baseUrl: baseUrl,
            refreshTokens: (_) async => null,
          ),
        );
        final dto = await ds.refresh(refreshToken);
        return (accessToken: dto.accessToken, refreshToken: dto.refreshToken);
      },
    );
    final repo = AuthRepositoryImpl(
      remote: AuthRemoteDatasourceImpl(client),
      tokenStore: store,
      sessionCache: sessions,
    );

    final session = await repo.login(email: email, password: password);
    expect(session.email, email);
    expect(session.accessToken, isNotEmpty);
    expect(session.refreshToken, isNotEmpty);
    expect(await store.readAccessToken(), session.accessToken);
    expect(await store.readRefreshToken(), session.refreshToken);

    final refreshed = await repo.refresh(session.refreshToken);
    expect(refreshed.accessToken, isNotEmpty);
    expect(refreshed.accessToken, isNot(equals(session.accessToken)));
    expect(await store.readAccessToken(), refreshed.accessToken);

    await repo.logout();
    expect(await store.readAccessToken(), isNull);
    expect(await repo.restoreSession(), isNull);
  });
}

Future<bool> _isApiUp(Dio dio) async {
  try {
    final res = await dio.post<dynamic>(
      '/api/v1/auth/login',
      data: {'email': 'probe@darb.test', 'password': 'not-a-real-password'},
      options: Options(validateStatus: (s) => s != null && s < 500),
    );
    return res.statusCode == 401 || res.statusCode == 400 || res.statusCode == 200;
  } catch (_) {
    return false;
  }
}

final class _MemoryTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }
}
