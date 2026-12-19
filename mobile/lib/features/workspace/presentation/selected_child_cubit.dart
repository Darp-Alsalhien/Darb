import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/workspace_profile.dart';

/// Parent-selected child for attendance / progress / achievements lists.
final class SelectedChildCubit extends Cubit<String?> {
  SelectedChildCubit() : super(null);

  void syncFromProfile(WorkspaceProfile? profile) {
    final ids = profile?.parentStudentIds ?? const <String>[];
    if (ids.isEmpty) {
      emit(null);
      return;
    }
    final current = state;
    if (current != null && ids.contains(current)) return;
    emit(null);
  }

  void select(String studentId) => emit(studentId);
  void selectAll() => emit(null);
  void clear() => emit(null);
}
