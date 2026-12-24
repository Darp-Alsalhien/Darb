import 'package:bloc_test/bloc_test.dart';
import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/features/circles/domain/entities/circle_create_input.dart';
import 'package:darb_mobile/features/circles/domain/repositories/circle_repository.dart';
import 'package:darb_mobile/features/circles/domain/use_cases/create_circle_use_case.dart';
import 'package:darb_mobile/features/circles/presentation/create/create_circle_cubit.dart';
import 'package:darb_mobile/features/circles/presentation/create/create_circle_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCircleRepository extends Mock implements CircleRepository {}

void main() {
  late _MockCircleRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const CircleCreateInput(
        mosqueId: 'm',
        teacherId: 't',
        name: 'n',
        level: CircleLevel.beginner,
        type: CircleType.inPerson,
      ),
    );
  });

  setUp(() {
    repo = _MockCircleRepository();
  });

  blocTest<CreateCircleCubit, CreateCircleState>(
    'emits submitting then success on create',
    build: () {
      when(() => repo.create(input: any(named: 'input')))
          .thenAnswer((_) async {});
      return CreateCircleCubit(CreateCircleUseCase(repo));
    },
    act: (c) => c.submit(
      mosqueId: 'm',
      teacherId: 't',
      name: 'Al-Baqarah',
      level: CircleLevel.intermediate,
      type: CircleType.hybrid,
    ),
    expect: () => [
      isA<CreateCircleState>()
          .having((s) => s.submitting, 'submitting', true),
      isA<CreateCircleState>().having((s) => s.success, 'success', true),
    ],
  );

  blocTest<CreateCircleCubit, CreateCircleState>(
    'emits error message on Failure',
    build: () {
      when(() => repo.create(input: any(named: 'input')))
          .thenThrow(const ServerFailure('capacity invalid'));
      return CreateCircleCubit(CreateCircleUseCase(repo));
    },
    act: (c) => c.submit(
      mosqueId: 'm',
      teacherId: 't',
      name: 'Al-Baqarah',
      level: CircleLevel.beginner,
      type: CircleType.inPerson,
    ),
    expect: () => [
      const CreateCircleState(submitting: true),
      const CreateCircleState(
        submitting: false,
        errorMessage: 'capacity invalid',
      ),
    ],
  );
}
