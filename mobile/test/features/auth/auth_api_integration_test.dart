import 'dart:math';

import 'package:dio/dio.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/storage/token_store.dart';
import 'package:darb_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:darb_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:darb_mobile/features/auth/data/session_cache.dart';
import 'package:flutter_test/flutter_test.dart';

/// Live API smoke against an isolated test backend.
///
/// It registers a real account, so there is no default URL: it runs only when
/// `--dart-define=API_BASE_URL=...` names the backend, and is skipped otherwise.
void main() {
  const baseUrl = String.fromEnvironment('API_BASE_URL');
  const skipReason = baseUrl == ''
      ? 'Live auth API test: pass --dart-define=API_BASE_URL=<isolated test '
          'backend, e.g. http://127.0.0.1:18089> to run it.'
      : null;

  late final Dio probe = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 3),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  test('login + refresh against live API', () async {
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
  }, skip: skipReason);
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
