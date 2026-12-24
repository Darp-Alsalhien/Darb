import 'package:bloc_test/bloc_test.dart';
import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:darb_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:darb_mobile/features/auth/domain/use_cases/login_use_case.dart';
import 'package:darb_mobile/features/auth/presentation/login/login_cubit.dart';
import 'package:darb_mobile/features/auth/presentation/login/login_state.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late AuthSessionCubit sessionCubit;
  late LoginCubit cubit;

  const session = AuthSession(
    accessToken: 'a',
    refreshToken: 'r',
    tokenType: 'Bearer',
    expiresIn: 900,
    userId: 'u1',
    fullName: 'Ahmed',
    role: 'STUDENT',
    email: 'a@darb.app',
  );

  setUp(() {
    repository = _MockAuthRepository();
    sessionCubit = AuthSessionCubit(repository);
    cubit = LoginCubit(
      loginUseCase: LoginUseCase(repository),
      sessionCubit: sessionCubit,
    );
  });

  tearDown(() async {
    await cubit.close();
    await sessionCubit.close();
  });

  blocTest<LoginCubit, LoginState>(
    'emits submitting then success and authenticates session',
    build: () {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => session);
      return cubit;
    },
    act: (c) => c.submit(email: 'a@darb.app', password: 'secret'),
    expect: () => [
      const LoginState(submitting: true),
      const LoginState(submitting: false),
    ],
    verify: (_) {
      expect(sessionCubit.state, isA<AuthSessionAuthenticated>());
    },
  );

  blocTest<LoginCubit, LoginState>(
    'emits error message on AuthFailure',
    build: () {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthFailure('bad creds'));
      return cubit;
    },
    act: (c) => c.submit(email: 'a@darb.app', password: 'nope'),
    expect: () => [
      const LoginState(submitting: true),
      const LoginState(submitting: false, errorMessage: 'bad creds'),
    ],
  );
}
