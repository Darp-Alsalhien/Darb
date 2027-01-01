import 'package:dio/dio.dart';

import '../../../core/network/all_pages.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_json.dart';
import '../domain/family_models.dart';

/// Reads about a parent's own children. Every method throws a `Failure`.
final class FamilyRepository {
  FamilyRepository(this._client);

  final ApiClient _client;

  Future<List<Child>> children() =>
      _list('/api/v1/parent-students/my-children', Child.fromJson);

  /// Newest first.
  Future<List<AttendanceEntry>> attendance(String studentId) => _list(
    '/api/v1/attendance/student/$studentId',
    AttendanceEntry.fromJson,
    query: const {'page': 0, 'size': 100, 'sort': 'sessionDate,desc'},
  );

  /// Every goal of the child: the list shows all of them, so every page is read.
  Future<List<ChildGoal>> goals(String studentId) async =>
      (await fetchAllPageMaps(_client.dio, '/api/v1/goals/student/$studentId'))
          .map(ChildGoal.fromJson)
          .toList(growable: false);

  Future<List<Recitation>> recitations(String studentId) => _list(
    '/api/v1/memorization/student/$studentId',
    Recitation.fromJson,
    query: const {'page': 0, 'size': 5, 'sort': 'sessionDate,desc'},
  );

  /// Every award of the child, read page by page.
  Future<List<Award>> awards(String studentId) async =>
      (await fetchAllPageMaps(
        _client.dio,
        '/api/v1/achievements/student/$studentId',
      )).map(Award.fromJson).toList(growable: false);

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) parse, {
    Map<String, Object>? query,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      return parseMapList(response.data).map(parse).toList(growable: false);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }
}
