import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../domain/repositories/workspace_repository.dart';
import 'workspace_state.dart';

final class WorkspaceCubit extends Cubit<WorkspaceState> {
  WorkspaceCubit(this._repository) : super(const WorkspaceState.loading());

  final WorkspaceRepository _repository;

  Future<void> load() async {
    emit(const WorkspaceState.loading());
    try {
      final profile = await _repository.getProfile();
      emit(WorkspaceState.ready(profile));
    } on Failure catch (e) {
      emit(WorkspaceState.error(e.message));
    } catch (e) {
      emit(WorkspaceState.error(e.toString()));
    }
  }

  void reset() => emit(const WorkspaceState.loading());
}
