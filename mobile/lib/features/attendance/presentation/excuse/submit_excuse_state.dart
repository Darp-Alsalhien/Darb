import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_excuse_state.freezed.dart';

@freezed
abstract class SubmitExcuseState with _$SubmitExcuseState {
  const factory SubmitExcuseState({
    @Default(false) bool submitting,
    @Default(false) bool success,
    String? errorMessage,
  }) = _SubmitExcuseState;
}
