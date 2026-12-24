import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/nav/role_nav.dart';
import '../../../core/error/failure.dart';
import '../../workspace/domain/entities/workspace_profile.dart';
import '../domain/repositories/resources_repository.dart';
import 'resource_detail_state.dart';

final class ResourceDetailCubit extends Cubit<ResourceDetailState> {
  ResourceDetailCubit({
    required ResourcesRepository repository,
    required this.destination,
    required this.id,
    this.profile,
    this.role,
  })  : _repository = repository,
        super(const ResourceDetailState.loading());

  final ResourcesRepository _repository;
  final AppDestination destination;
  final String id;
  final WorkspaceProfile? profile;
  final String? role;

  Future<void> load() async {
    emit(const ResourceDetailState.loading());
    try {
      final item = await _repository.getById(
        destination: destination,
        id: id,
        profile: profile,
        role: role,
      );
      emit(ResourceDetailState.ready(item));
    } on Failure catch (e) {
      emit(ResourceDetailState.error(e.message));
    } catch (e) {
      emit(ResourceDetailState.error(e.toString()));
    }
  }
}
