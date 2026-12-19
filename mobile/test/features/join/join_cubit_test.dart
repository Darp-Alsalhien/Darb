import 'package:bloc_test/bloc_test.dart';
import 'package:darb_mobile/features/join/domain/entities/join_preview.dart';
import 'package:darb_mobile/features/join/domain/entities/join_role.dart';
import 'package:darb_mobile/features/join/domain/repositories/join_repository.dart';
import 'package:darb_mobile/features/join/domain/use_cases/join_mosque_use_case.dart';
import 'package:darb_mobile/features/join/presentation/join_cubit.dart';
import 'package:darb_mobile/features/join/presentation/join_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockJoinRepository extends Mock implements JoinRepository {}

void main() {
  late _MockJoinRepository repository;
  late JoinCubit cubit;

  setUpAll(() {
    registerFallbackValue(JoinRole.student);
  });

  setUp(() {
    repository = _MockJoinRepository();
    cubit = JoinCubit(JoinMosqueUseCase(repository));
  });

  tearDown(() async {
    await cubit.close();
  });

  blocTest<JoinCubit, JoinState>(
    'emits submitting then success on student join',
    build: () {
      when(
        () => repository.joinAsStudent(inviteCode: any(named: 'inviteCode')),
      ).thenAnswer((_) async {});
      return cubit;
    },
    seed: () => const JoinState(
      inviteCode: 'ABC123',
      role: JoinRole.student,
    ),
    act: (c) => c.submit(),
    expect: () => [
      isA<JoinState>().having((s) => s.submitting, 'submitting', true),
      isA<JoinState>()
          .having((s) => s.submitting, 'submitting', false)
          .having((s) => s.success, 'success', true),
    ],
    verify: (_) {
      verify(
        () => repository.joinAsStudent(inviteCode: 'ABC123'),
      ).called(1);
      verifyNever(
        () => repository.joinAsTeacher(inviteCode: any(named: 'inviteCode')),
      );
      verifyNever(
        () => repository.joinAsParent(inviteCode: any(named: 'inviteCode')),
      );
    },
  );

  blocTest<JoinCubit, JoinState>(
    'emits preview label on successful preview',
    build: () {
      when(
        () => repository.preview(
          role: any(named: 'role'),
          inviteCode: any(named: 'inviteCode'),
        ),
      ).thenAnswer(
        (_) async => const JoinPreview(mosqueName: 'Al-Noor Mosque'),
      );
      return cubit;
    },
    seed: () => const JoinState(
      inviteCode: 'ABC123',
      role: JoinRole.student,
    ),
    act: (c) => c.preview(),
    expect: () => [
      isA<JoinState>().having((s) => s.previewing, 'previewing', true),
      isA<JoinState>()
          .having((s) => s.previewing, 'previewing', false)
          .having((s) => s.previewLabel, 'previewLabel', 'Al-Noor Mosque'),
    ],
  );
}
