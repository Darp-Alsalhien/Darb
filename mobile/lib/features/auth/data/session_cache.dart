import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/entities/auth_session.dart';
import 'dto/auth_dto.dart';

abstract interface class SessionCache {
  Future<void> save(AuthSession session);
  Future<AuthSession?> read();
  Future<void> clear();
}

final class SecureSessionCache implements SessionCache {
  SecureSessionCache({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'darb.auth_session';
  final FlutterSecureStorage _storage;

  @override
  Future<void> save(AuthSession session) async {
    await _storage.write(
      key: _key,
      value: jsonEncode(
        AuthResponseDto(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          tokenType: session.tokenType,
          expiresIn: session.expiresIn,
          userId: session.userId,
          fullName: session.fullName,
          role: session.role,
          email: session.email,
        ).toJson(),
      ),
    );
  }

  @override
  Future<AuthSession?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthResponseDto.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      ).toDomain();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

final class MemorySessionCache implements SessionCache {
  AuthSession? _session;

  @override
  Future<void> clear() async => _session = null;

  @override
  Future<AuthSession?> read() async => _session;

  @override
  Future<void> save(AuthSession session) async => _session = session;
}
