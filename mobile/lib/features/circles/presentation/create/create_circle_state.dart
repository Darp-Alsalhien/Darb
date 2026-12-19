import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_circle_state.freezed.dart';

@freezed
abstract class CreateCircleState with _$CreateCircleState {
  const factory CreateCircleState({
    @Default(false) bool submitting,
    @Default(false) bool success,
    String? errorMessage,
  }) = _CreateCircleState;
}
