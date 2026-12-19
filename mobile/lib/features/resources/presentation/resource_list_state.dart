import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/catalog_item.dart';

part 'resource_list_state.freezed.dart';

@freezed
abstract class ResourceListState with _$ResourceListState {
  const factory ResourceListState.loading() = ResourceListLoading;
  const factory ResourceListState.ready(List<CatalogItem> items) =
      ResourceListReady;
  const factory ResourceListState.error(String message) = ResourceListError;
}
