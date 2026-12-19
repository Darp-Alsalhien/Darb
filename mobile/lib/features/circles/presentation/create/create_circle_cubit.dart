import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../domain/entities/circle_create_input.dart';
import '../../domain/use_cases/create_circle_use_case.dart';
import 'create_circle_state.dart';

final class CreateCircleCubit extends Cubit<CreateCircleState> {
  CreateCircleCubit(this._createCircle) : super(const CreateCircleState());

  final CreateCircleUseCase _createCircle;

  Future<void> submit({
    required String mosqueId,
    required String teacherId,
    required String name,
    required CircleLevel level,
    required CircleType type,
    CircleStatus? status,
    int? capacity,
    String? startTime,
    String? endTime,
    String? daysOfWeek,
    String? roomOrLink,
    int? lateThresholdMinutes,
    String? monthlyFee,
  }) async {
    emit(
      state.copyWith(
        submitting: true,
        success: false,
        errorMessage: null,
      ),
    );
    try {
      await _createCircle(
        input: CircleCreateInput(
          mosqueId: mosqueId.trim(),
          teacherId: teacherId.trim(),
          name: name.trim(),
          level: level,
          type: type,
          status: status,
          capacity: capacity,
          startTime: _emptyToNull(startTime),
          endTime: _emptyToNull(endTime),
          daysOfWeek: _emptyToNull(daysOfWeek),
          roomOrLink: _emptyToNull(roomOrLink),
          lateThresholdMinutes: lateThresholdMinutes,
          monthlyFee: _emptyToNull(monthlyFee),
        ),
      );
      emit(
        state.copyWith(
          submitting: false,
          success: true,
          errorMessage: null,
        ),
      );
    } on Failure catch (f) {
      emit(
        state.copyWith(
          submitting: false,
          success: false,
          errorMessage: f.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          submitting: false,
          success: false,
          errorMessage: AppL10n.text(
            (l10n) => l10n.couldNotCreateCircle,
            'Could not create circle',
          ),
        ),
      );
    }
  }

  static String? _emptyToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
