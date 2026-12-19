import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/storage/token_store.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../session_cache.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDatasource remote,
    required TokenStore tokenStore,
    required SessionCache sessionCache,
  })  : _remote = remote,
        _tokenStore = tokenStore,
        _sessionCache = sessionCache;

  final AuthRemoteDatasource _remote;
  final TokenStore _tokenStore;
  final SessionCache _sessionCache;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final dto = await _remote.login(email: email, password: password);
      return await _persist(dto.toDomain());
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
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
    try {
      await _remote.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        role: role,
        gender: gender,
        dateOfBirth: dateOfBirth,
      );
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    try {
      final dto = await _remote.refresh(refreshToken);
      return await _persist(dto.toDomain());
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final access = await _tokenStore.readAccessToken();
    final refreshToken = await _tokenStore.readRefreshToken();
    if (access == null ||
        access.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      return null;
    }

    final cached = await _sessionCache.read();
    if (cached == null) {
      try {
        return await refresh(refreshToken);
      } catch (_) {
        await logout();
        return null;
      }
    }

    return AuthSession(
      accessToken: access,
      refreshToken: refreshToken,
      tokenType: cached.tokenType,
      expiresIn: cached.expiresIn,
      userId: cached.userId,
      fullName: cached.fullName,
      role: cached.role,
      email: cached.email,
    );
  }

  @override
  Future<void> logout() async {
    await _tokenStore.clear();
    await _sessionCache.clear();
  }

  Future<AuthSession> _persist(AuthSession session) async {
    await _tokenStore.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    await _sessionCache.save(session);
    return session;
  }
}
