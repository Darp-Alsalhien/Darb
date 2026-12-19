import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/entities/memorization_session.dart';
import '../../domain/use_cases/update_memorization_use_case.dart';

final class EditMemorizationState extends Equatable {
  const EditMemorizationState({
    this.submitting = false,
    this.success = false,
    this.errorMessage,
  });

  final bool submitting;
  final bool success;
  final String? errorMessage;

  EditMemorizationState copyWith({
    bool? submitting,
    bool? success,
    String? errorMessage,
  }) {
    return EditMemorizationState(
      submitting: submitting ?? this.submitting,
      success: success ?? this.success,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [submitting, success, errorMessage];
}

final class EditMemorizationCubit extends Cubit<EditMemorizationState> {
  EditMemorizationCubit({
    required UpdateMemorizationUseCase updateMemorizationUseCase,
    required this.sessionId,
  })  : _update = updateMemorizationUseCase,
        super(const EditMemorizationState());

  final UpdateMemorizationUseCase _update;
  final String sessionId;

  Future<void> submit({
    RecitationGrade? grade,
    int? tajweedScore,
    String? teacherNotes,
    String? audioUrl,
  }) async {
    emit(const EditMemorizationState(submitting: true));
    try {
      await _update(
        id: sessionId,
        input: MemorizationUpdateInput(
          grade: grade,
          tajweedScore: tajweedScore,
          teacherNotes: teacherNotes,
          audioUrl: audioUrl,
        ),
      );
      emit(const EditMemorizationState(success: true));
    } on Failure catch (f) {
      emit(EditMemorizationState(errorMessage: f.message));
    } catch (_) {
      emit(EditMemorizationState(
        errorMessage: AppL10n.text(
          (l10n) => l10n.couldNotUpdate,
          'Could not update',
        ),
      ));
    }
  }
}
