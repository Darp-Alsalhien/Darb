import '../entities/auth_session.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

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

  Future<AuthSession> refresh(String refreshToken);

  Future<AuthSession?> restoreSession();

  Future<void> logout();
}
