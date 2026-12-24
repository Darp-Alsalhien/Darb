import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/nav/role_nav.dart';
import '../../../core/error/failure.dart';
import '../../workspace/domain/entities/workspace_profile.dart';
import '../domain/repositories/resources_repository.dart';
import 'resource_list_state.dart';

final class ResourceListCubit extends Cubit<ResourceListState> {
  ResourceListCubit({
    required ResourcesRepository repository,
    required this.destination,
    this.profile,
    this.role,
    this.selectedStudentId,
    this.selectedMosqueId,
    this.selectedCircleId,
  })  : _repository = repository,
        super(const ResourceListState.loading());

  final ResourcesRepository _repository;
  final AppDestination destination;
  final WorkspaceProfile? profile;
  final String? role;
  final String? selectedStudentId;
  final String? selectedMosqueId;
  final String? selectedCircleId;

  Future<void> load() async {
    emit(const ResourceListState.loading());
    try {
      final items = await _repository.list(
        destination: destination,
        profile: profile,
        role: role,
        selectedStudentId: selectedStudentId,
        selectedMosqueId: selectedMosqueId,
        selectedCircleId: selectedCircleId,
      );
      emit(ResourceListState.ready(items));
    } on Failure catch (e) {
      emit(ResourceListState.error(e.message));
    } catch (e) {
      emit(ResourceListState.error(e.toString()));
    }
  }
}
