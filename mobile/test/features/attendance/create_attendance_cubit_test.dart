import 'package:bloc_test/bloc_test.dart';
import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/features/attendance/domain/entities/attendance_create_input.dart';
import 'package:darb_mobile/features/attendance/domain/entities/excuse_input.dart';
import 'package:darb_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:darb_mobile/features/attendance/domain/use_cases/create_attendance_use_case.dart';
import 'package:darb_mobile/features/attendance/domain/use_cases/submit_excuse_use_case.dart';
import 'package:darb_mobile/features/attendance/presentation/create/create_attendance_cubit.dart';
import 'package:darb_mobile/features/attendance/presentation/create/create_attendance_state.dart';
import 'package:darb_mobile/features/attendance/presentation/excuse/submit_excuse_cubit.dart';
import 'package:darb_mobile/features/attendance/presentation/excuse/submit_excuse_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAttendanceRepository extends Mock implements AttendanceRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const AttendanceCreateInput(
        enrollmentId: 'e',
        circleId: 'c',
        sessionDate: '2026-12-18',
        status: AttendanceStatus.present,
      ),
    );
    registerFallbackValue(const ExcuseInput());
  });

  group('CreateAttendanceCubit', () {
    late _MockAttendanceRepository repository;
    late CreateAttendanceCubit cubit;

    setUp(() {
      repository = _MockAttendanceRepository();
      cubit = CreateAttendanceCubit(
        createAttendanceUseCase: CreateAttendanceUseCase(repository),
      );
    });

    tearDown(() async {
      await cubit.close();
    });

    blocTest<CreateAttendanceCubit, CreateAttendanceState>(
      'emits submitting then success on create',
      build: () {
        when(() => repository.create(any())).thenAnswer((_) async {});
        return cubit;
      },
      act: (c) => c.submit(
        enrollmentId: 'e1',
        circleId: 'c1',
        sessionDate: '2026-12-18',
        status: AttendanceStatus.present,
      ),
      expect: () => [
        isA<CreateAttendanceState>().having(
          (s) => s.submitting,
          'submitting',
          true,
        ),
        isA<CreateAttendanceState>().having((s) => s.success, 'success', true),
      ],
      verify: (_) {
        verify(
          () => repository.create(
            any(
              that: isA<AttendanceCreateInput>()
                  .having((i) => i.enrollmentId, 'enrollmentId', 'e1')
                  .having((i) => i.circleId, 'circleId', 'c1')
                  .having((i) => i.sessionDate, 'sessionDate', '2026-12-18')
                  .having((i) => i.status, 'status', AttendanceStatus.present),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<CreateAttendanceCubit, CreateAttendanceState>(
      'emits error message on Failure',
      build: () {
        when(() => repository.create(any()))
            .thenThrow(const ServerFailure('bad request'));
        return cubit;
      },
      act: (c) => c.submit(
        enrollmentId: 'e1',
        circleId: 'c1',
        sessionDate: '2026-12-18',
        status: AttendanceStatus.absent,
      ),
      expect: () => [
        const CreateAttendanceState(submitting: true),
        const CreateAttendanceState(
          submitting: false,
          errorMessage: 'bad request',
        ),
      ],
    );
  });

  group('SubmitExcuseCubit', () {
    late _MockAttendanceRepository repository;
    late SubmitExcuseCubit cubit;

    setUp(() {
      repository = _MockAttendanceRepository();
      cubit = SubmitExcuseCubit(
        submitExcuseUseCase: SubmitExcuseUseCase(repository),
        attendanceId: 'att-1',
      );
    });

    tearDown(() async {
      await cubit.close();
    });

    blocTest<SubmitExcuseCubit, SubmitExcuseState>(
      'emits submitting then success on excuse',
      build: () {
        when(() => repository.submitExcuse(any(), any()))
            .thenAnswer((_) async {});
        return cubit;
      },
      act: (c) => c.submit(
        absenceReason: AbsenceReason.sick,
        excuseDocumentUrl: 'https://example.com/note.pdf',
      ),
      expect: () => [
        isA<SubmitExcuseState>().having(
          (s) => s.submitting,
          'submitting',
          true,
        ),
        isA<SubmitExcuseState>().having((s) => s.success, 'success', true),
      ],
      verify: (_) {
        verify(
          () => repository.submitExcuse(
            'att-1',
            any(
              that: isA<ExcuseInput>()
                  .having((i) => i.absenceReason, 'reason', AbsenceReason.sick)
                  .having(
                    (i) => i.excuseDocumentUrl,
                    'url',
                    'https://example.com/note.pdf',
                  ),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<SubmitExcuseCubit, SubmitExcuseState>(
      'emits error message on Failure',
      build: () {
        when(() => repository.submitExcuse(any(), any()))
            .thenThrow(const ServerFailure('excuse rejected'));
        return cubit;
      },
      act: (c) => c.submit(absenceReason: AbsenceReason.family),
      expect: () => [
        const SubmitExcuseState(submitting: true),
        const SubmitExcuseState(
          submitting: false,
          errorMessage: 'excuse rejected',
        ),
      ],
    );
  });
}
