import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/workspace_profile.dart';

/// SUPER_ADMIN page-level mosque context (web picks mosque per page).
final class MosqueContextCubit extends Cubit<String?> {
  MosqueContextCubit() : super(null);

  void syncFromProfile(WorkspaceProfile? profile) {
    final mosqueId = profile?.mosqueId;
    if (mosqueId != null && mosqueId.isNotEmpty) {
      emit(mosqueId);
    }
  }

  void select(String? mosqueId) => emit(mosqueId);

  void clear() => emit(null);
}
