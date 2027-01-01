import 'package:dio/dio.dart';

import '../error/failure.dart';
import 'api_json.dart';

/// Page size for reads that need every row.
const int allPagesSize = 100;

/// Stops a runaway loop if the server keeps answering with more pages.
const int _maxPages = 1000;

/// Reads every page of a list and returns each row once, in order.
///
/// Rows are sorted by `id` as the last key, so equal sort values keep the same order on
/// every page and no row is skipped or repeated. Throws instead of returning a partial list.
Future<List<Map<String, dynamic>>> fetchAllPageMaps(
  Dio dio,
  String path, {
  Map<String, dynamic>? query,
  int size = allPagesSize,
}) async {
  try {
    final rows = <Map<String, dynamic>>[];
    final seen = <Object>{};
    final sorts = <Object>[?query?['sort'] as Object?, 'id,asc'];
    for (var page = 0; page < _maxPages; page++) {
      final response = await dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {...?query, 'page': page, 'size': size, 'sort': sorts},
      );
      final items = parseMapList(response.data);
      for (final item in items) {
        final id = item['id'];
        if (id == null || seen.add(id)) rows.add(item);
      }
      if (pageIsLast(response.data, itemCount: items.length, size: size)) {
        return rows;
      }
    }
    throw const ServerFailure();
  } on DioException catch (e) {
    throw mapDioFailure(e);
  }
}
