import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/join_role.dart';

part 'join_state.freezed.dart';

@freezed
abstract class JoinState with _$JoinState {
  const factory JoinState({
    @Default('') String inviteCode,
    @Default(JoinRole.student) JoinRole role,
    @Default(false) bool submitting,
    @Default(false) bool previewing,
    @Default(false) bool success,
    String? previewLabel,
    String? errorMessage,
  }) = _JoinState;
}
