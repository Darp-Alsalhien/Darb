import 'package:darb_mobile/core/network/api_response.dart';
import 'package:darb_mobile/features/auth/data/dto/auth_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses login ApiResponse envelope', () {
    final json = {
      'success': true,
      'message': 'Login successful',
      'data': {
        'accessToken': 'access',
        'refreshToken': 'refresh',
        'tokenType': 'Bearer',
        'expiresIn': 900,
        'userId': '11111111-1111-1111-1111-111111111111',
        'fullName': 'Ahmed',
        'role': 'STUDENT',
        'email': 'ahmed@darb.app',
      },
    };

    final envelope = ApiResponse<AuthResponseDto>.fromJson(
      json,
      (Object? value) =>
          AuthResponseDto.fromJson(value! as Map<String, dynamic>),
    );

    expect(envelope.success, isTrue);
    expect(envelope.message, 'Login successful');
    expect(envelope.data?.email, 'ahmed@darb.app');
    expect(envelope.data?.toDomain().fullName, 'Ahmed');
  });
}
