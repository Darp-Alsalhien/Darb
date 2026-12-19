import 'package:bloc_test/bloc_test.dart';
import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/features/memorization/domain/entities/memorization_session.dart';
import 'package:darb_mobile/features/memorization/domain/repositories/memorization_repository.dart';
import 'package:darb_mobile/features/memorization/domain/use_cases/create_memorization_use_case.dart';
import 'package:darb_mobile/features/memorization/presentation/create/create_memorization_cubit.dart';
import 'package:darb_mobile/features/memorization/presentation/create/create_memorization_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockMemorizationRepository extends Mock
    implements MemorizationRepository {}

void main() {
  late _MockMemorizationRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const MemorizationCreateInput(
        studentId: 's',
        circleId: 'c',
        teacherId: 't',
        surahNumber: 1,
        ayahFrom: 1,
        ayahTo: 1,
        sessionDate: '2026-01-01',
      ),
    );
  });

  setUp(() {
    repo = _MockMemorizationRepository();
  });

  blocTest<CreateMemorizationCubit, CreateMemorizationState>(
    'emits submitting then success on create',
    build: () {
      when(() => repo.create(input: any(named: 'input')))
          .thenAnswer((_) async {});
      return CreateMemorizationCubit(CreateMemorizationUseCase(repo));
    },
    act: (c) => c.submit(
      studentId: 's',
      circleId: 'c',
      teacherId: 't',
      surahNumber: 1,
      ayahFrom: 1,
      ayahTo: 7,
      sessionDate: '2026-12-18',
    ),
    expect: () => [
      isA<CreateMemorizationState>()
          .having((s) => s.submitting, 'submitting', true),
      isA<CreateMemorizationState>()
          .having((s) => s.success, 'success', true),
    ],
  );

  blocTest<CreateMemorizationCubit, CreateMemorizationState>(
    'emits error message on Failure',
    build: () {
      when(() => repo.create(input: any(named: 'input')))
          .thenThrow(const ServerFailure('invalid range'));
      return CreateMemorizationCubit(CreateMemorizationUseCase(repo));
    },
    act: (c) => c.submit(
      studentId: 's',
      circleId: 'c',
      teacherId: 't',
      surahNumber: 1,
      ayahFrom: 1,
      ayahTo: 7,
      sessionDate: '2026-12-18',
    ),
    expect: () => [
      const CreateMemorizationState(submitting: true),
      const CreateMemorizationState(
        submitting: false,
        errorMessage: 'invalid range',
      ),
    ],
  );
}
