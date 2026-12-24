import 'package:bloc_test/bloc_test.dart';
import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/features/memorization/domain/entities/memorization_session.dart';
import 'package:darb_mobile/features/memorization/domain/repositories/memorization_repository.dart';
import 'package:darb_mobile/features/memorization/domain/use_cases/update_memorization_use_case.dart';
import 'package:darb_mobile/features/memorization/presentation/edit/edit_memorization_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements MemorizationRepository {}

void main() {
  late _MockRepo repository;

  setUpAll(() {
    registerFallbackValue(const MemorizationUpdateInput());
  });

  setUp(() {
    repository = _MockRepo();
  });

  blocTest<EditMemorizationCubit, EditMemorizationState>(
    'emits submitting then success on update',
    build: () {
      when(
        () => repository.update(
          id: any(named: 'id'),
          input: any(named: 'input'),
        ),
      ).thenAnswer((_) async {});
      return EditMemorizationCubit(
        updateMemorizationUseCase: UpdateMemorizationUseCase(repository),
        sessionId: 'sess-1',
      );
    },
    act: (c) => c.submit(grade: RecitationGrade.good, tajweedScore: 80),
    expect: () => [
      const EditMemorizationState(submitting: true),
      const EditMemorizationState(success: true),
    ],
  );

  blocTest<EditMemorizationCubit, EditMemorizationState>(
    'emits error on Failure',
    build: () {
      when(
        () => repository.update(
          id: any(named: 'id'),
          input: any(named: 'input'),
        ),
      ).thenThrow(const ServerFailure('rejected'));
      return EditMemorizationCubit(
        updateMemorizationUseCase: UpdateMemorizationUseCase(repository),
        sessionId: 'sess-1',
      );
    },
    act: (c) => c.submit(grade: RecitationGrade.poor),
    expect: () => [
      const EditMemorizationState(submitting: true),
      const EditMemorizationState(errorMessage: 'rejected'),
    ],
  );
}
