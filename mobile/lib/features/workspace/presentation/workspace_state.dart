import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/workspace_profile.dart';

part 'workspace_state.freezed.dart';

@freezed
abstract class WorkspaceState with _$WorkspaceState {
  const factory WorkspaceState.loading() = WorkspaceLoading;
  const factory WorkspaceState.ready(WorkspaceProfile? profile) =
      WorkspaceReady;
  const factory WorkspaceState.error(String message) = WorkspaceError;
}
