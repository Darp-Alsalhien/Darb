import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_memorization_state.freezed.dart';

@freezed
abstract class CreateMemorizationState with _$CreateMemorizationState {
  const factory CreateMemorizationState({
    @Default(false) bool submitting,
    @Default(false) bool success,
    String? errorMessage,
  }) = _CreateMemorizationState;
}
