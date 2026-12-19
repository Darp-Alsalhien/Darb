import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/catalog_item.dart';

part 'resource_detail_state.freezed.dart';

@freezed
abstract class ResourceDetailState with _$ResourceDetailState {
  const factory ResourceDetailState.loading() = ResourceDetailLoading;
  const factory ResourceDetailState.ready(CatalogItem item) =
      ResourceDetailReady;
  const factory ResourceDetailState.error(String message) = ResourceDetailError;
}
