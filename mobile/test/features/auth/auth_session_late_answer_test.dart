import 'dart:async';

import 'package:darb_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:darb_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _sessionA = AuthSession(
  accessToken: 'access-a',
  refreshToken: 'refresh-a',
  tokenType: 'Bearer',
  expiresIn: 900,
  userId: 'user-a',
  fullName: 'Account A',
  role: 'STUDENT',
  email: 'a@darb.app',
);

const _sessionB = AuthSession(
  accessToken: 'access-b',
  refreshToken: 'refresh-b',
  tokenType: 'Bearer',
  expiresIn: 900,
  userId: 'user-b',
  fullName: 'Account B',
  role: 'STUDENT',
  email: 'b@darb.app',
);

void main() {
  late _MockAuthRepository repository;
  late AuthSessionCubit cubit;

  setUp(() {
    repository = _MockAuthRepository();
    cubit = AuthSessionCubit(repository);
    when(() => repository.logout()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await cubit.close();
  });

  test('restore without interruption authenticates', () async {
    when(() => repository.restoreSession())
        .thenAnswer((_) async => _sessionA);

    await cubit.restore();
    expect(cubit.state, const AuthSessionState.authenticated(_sessionA));
  });

  test(
    'restore answer that arrives after logout does not authenticate',
    () async {
      final restoreAnswer = Completer<AuthSession?>();
      when(() => repository.restoreSession())
          .thenAnswer((_) => restoreAnswer.future);

      final restoring = cubit.restore();
      await cubit.logout();
      expect(cubit.state, const AuthSessionState.unauthenticated());

      restoreAnswer.complete(_sessionA);
      await restoring;
      expect(cubit.state, const AuthSessionState.unauthenticated());
    },
  );

  test(
    'restore answer that arrives after sign-in does not replace the new session',
    () async {
      final restoreAnswer = Completer<AuthSession?>();
      when(() => repository.restoreSession())
          .thenAnswer((_) => restoreAnswer.future);

      final restoring = cubit.restore();
      cubit.onLoggedIn(_sessionB);

      restoreAnswer.complete(_sessionA);
      await restoring;
      expect(cubit.state, const AuthSessionState.authenticated(_sessionB));
    },
  );
}
