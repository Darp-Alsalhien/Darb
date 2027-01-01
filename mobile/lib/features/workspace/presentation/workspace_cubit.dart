import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../domain/repositories/workspace_repository.dart';
import 'workspace_state.dart';

final class WorkspaceCubit extends Cubit<WorkspaceState> {
  WorkspaceCubit(this._repository) : super(const WorkspaceState.loading());

  final WorkspaceRepository _repository;
  var _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    bool stale() => isClosed || generation != _generation;
    emit(const WorkspaceState.loading());
    try {
      final profile = await _repository.getProfile();
      if (stale()) return;
      emit(WorkspaceState.ready(profile));
    } on Failure catch (e) {
      if (!stale()) emit(WorkspaceState.error(e.message));
    } catch (e) {
      if (!stale()) emit(WorkspaceState.error(e.toString()));
    }
  }

  /// Sign-out: answers to loads started before this call are dropped.
  void reset() {
    _generation++;
    emit(const WorkspaceState.loading());
  }
}
