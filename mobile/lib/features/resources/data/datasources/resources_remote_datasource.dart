import 'package:dio/dio.dart';

import '../../../../app/nav/role_nav.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/network/mosque_scope.dart';
import '../../../workspace/domain/entities/workspace_profile.dart';
import '../../domain/entities/catalog_item.dart';
import '../catalog_mapper.dart';
import '../resource_list_paths.dart';

abstract interface class ResourcesRemoteDatasource {
  Future<List<CatalogItem>> list({
    required AppDestination destination,
    WorkspaceProfile? profile,
    String? role,
    String? selectedStudentId,
    String? selectedMosqueId,
    String? selectedCircleId,
  });

  Future<CatalogItem> getById({
    required AppDestination destination,
    required String id,
    WorkspaceProfile? profile,
    String? role,
  });
}

final class ResourcesRemoteDatasourceImpl implements ResourcesRemoteDatasource {
  ResourcesRemoteDatasourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<CatalogItem>> list({
    required AppDestination destination,
    WorkspaceProfile? profile,
    String? role,
    String? selectedStudentId,
    String? selectedMosqueId,
    String? selectedCircleId,
  }) async {
    try {
      final normalized =
          role == null || role.isEmpty ? null : normalizeRole(role);
      final scopedStudent = selectedStudentId != null &&
          selectedStudentId.isNotEmpty;

      if (destination == AppDestination.progress &&
          !scopedStudent &&
          _isStaffProgressList(profile, role)) {
        if (normalized == 'SUPER_ADMIN' &&
            (selectedMosqueId == null || selectedMosqueId.isEmpty)) {
          return const [];
        }
        return await _listStaffMemorization(selectedMosqueId);
      }
      if (destination == AppDestination.achievements &&
          !scopedStudent &&
          normalized == 'TEACHER') {
        return await _listTeacherAchievements();
      }
      if (normalized == 'PARENT' &&
          !scopedStudent &&
          (destination == AppDestination.attendance ||
              destination == AppDestination.achievements ||
              destination == AppDestination.progress)) {
        return await _listParentScoped(destination, profile);
      }
      if (destination == AppDestination.circles &&
          (normalized == 'STUDENT' || normalized == 'PARENT')) {
        return await _listMemberCircles(
          profile: profile,
          role: normalized,
          selectedStudentId: selectedStudentId,
        );
      }

      if (destinationRequiresMosqueScope(
            role: normalized,
            destination: destination,
          ) &&
          (selectedMosqueId == null || selectedMosqueId.isEmpty)) {
        return const [];
      }

      final path = resourceListPath(
        destination: destination,
        profile: profile,
        role: role,
        selectedStudentId: selectedStudentId,
        selectedMosqueId: selectedMosqueId,
        selectedCircleId: selectedCircleId,
      );
      if (path == null) return const [];
      var rawItems = await _getAllMaps(path);
      if (catalogUsesClientMosqueFilter(normalized) &&
          selectedMosqueId != null &&
          selectedMosqueId.isNotEmpty &&
          _destinationUsesMosqueScope(destination)) {
        rawItems = await _filterByMosque(
          destination: destination,
          rawItems: rawItems,
          selectedMosqueId: selectedMosqueId,
        );
      }
      if (normalized == 'PARENT' &&
          selectedStudentId != null &&
          selectedStudentId.isNotEmpty &&
          destination == AppDestination.students) {
        rawItems = rawItems.where((raw) {
          final id = '${raw['id'] ?? raw['studentId'] ?? ''}';
          return id == selectedStudentId;
        }).toList(growable: false);
      }
      return rawItems.map(mapCatalogItem).toList(growable: false);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  bool _destinationUsesMosqueScope(AppDestination destination) {
    return destination == AppDestination.students ||
        destination == AppDestination.teachers ||
        destination == AppDestination.enrollments ||
        destination == AppDestination.circles ||
        destination == AppDestination.attendance ||
        destination == AppDestination.parentStudents ||
        destination == AppDestination.payments ||
        destination == AppDestination.mosqueAdmins;
  }

  Future<List<Map<String, dynamic>>> _filterByMosque({
    required AppDestination destination,
    required List<Map<String, dynamic>> rawItems,
    required String selectedMosqueId,
  }) async {
    Map<String, String>? circleMosqueById;
    Map<String, String>? studentMosqueById;
    if (destination == AppDestination.attendance ||
        destination == AppDestination.enrollments) {
      circleMosqueById = await _circleMosqueById(rawItems);
    }
    if (destination == AppDestination.parentStudents) {
      final students = await _getAllMaps('/api/v1/students');
      studentMosqueById = {
        for (final student in students)
          if ('${student['id'] ?? ''}'.isNotEmpty)
            '${student['id']}': '${student['mosqueId'] ?? ''}',
      };
    }
    return rawItems
        .where(
          (raw) => recordMatchesSelectedMosque(
            raw: raw,
            selectedMosqueId: selectedMosqueId,
            circleMosqueById: circleMosqueById,
            studentMosqueById: studentMosqueById,
          ),
        )
        .toList(growable: false);
  }

  Future<Map<String, String>> _circleMosqueById(
    List<Map<String, dynamic>> rows,
  ) async {
    final circles = await _getAllMaps('/api/v1/circles');
    final map = <String, String>{
      for (final circle in circles)
        if ('${circle['id'] ?? ''}'.isNotEmpty)
          '${circle['id']}': '${circle['mosqueId'] ?? ''}',
    };
    final missing = rows
        .map((raw) => raw['circleId']?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty && !map.containsKey(id))
        .toSet();
    for (final circleId in missing) {
      try {
        final response = await _client.dio.get<Map<String, dynamic>>(
          '/api/v1/circles/$circleId',
        );
        final circle = parseMap(response.data);
        final mosqueId = circle['mosqueId']?.toString();
        if (mosqueId != null && mosqueId.isNotEmpty) {
          map[circleId] = mosqueId;
        }
      } on DioException {
        // Fail closed: unresolved circles stay out of the mosque filter.
      }
    }
    return map;
  }

  bool _isStaffProgressList(WorkspaceProfile? profile, String? role) {
    final studentId = profile?.studentId;
    if (studentId != null && studentId.isNotEmpty) return false;
    if (profile != null && profile.parentStudentIds.isNotEmpty) return false;
    final normalized =
        role == null || role.isEmpty ? null : normalizeRole(role);
    return normalized == 'TEACHER' ||
        normalized == 'MOSQUE_ADMIN' ||
        normalized == 'SUPER_ADMIN';
  }

  Future<List<CatalogItem>> _listStaffMemorization([String? mosqueId]) async {
    var circles = await _getAllMaps('/api/v1/circles');
    if (mosqueId != null && mosqueId.isNotEmpty) {
      circles = circles
          .where(
            (circle) => recordMatchesSelectedMosque(
              raw: circle,
              selectedMosqueId: mosqueId,
            ),
          )
          .toList(growable: false);
    }
    if (circles.isEmpty) return const [];

    final batches = await Future.wait(
      circles.map((circle) async {
        final id = '${circle['id']}';
        return _getAllItems('/api/v1/memorization/circle/$id');
      }),
    );
    return [for (final batch in batches) ...batch];
  }

  Future<List<CatalogItem>> _listTeacherAchievements() async {
    final students = await _getAllMaps('/api/v1/students');
    if (students.isEmpty) return const [];
    final batches = await Future.wait(
      students.map((student) async {
        final id = '${student['id']}';
        return _getAllItems('/api/v1/achievements/student/$id');
      }),
    );
    return _dedupe(batches);
  }

  Future<List<CatalogItem>> _listParentScoped(
    AppDestination destination,
    WorkspaceProfile? profile,
  ) async {
    final studentIds = profile?.parentStudentIds ?? const <String>[];
    if (studentIds.isEmpty) return const [];
    final batches = await Future.wait(
      studentIds.map((studentId) async {
        final path = switch (destination) {
          AppDestination.attendance => '/api/v1/attendance/student/$studentId',
          AppDestination.achievements =>
            '/api/v1/achievements/student/$studentId',
          AppDestination.progress => '/api/v1/memorization/student/$studentId',
          _ => null,
        };
        if (path == null) return const <CatalogItem>[];
        return _getAllItems(path);
      }),
    );
    return _dedupe(batches);
  }

  Future<List<CatalogItem>> _listMemberCircles({
    required WorkspaceProfile? profile,
    required String? role,
    required String? selectedStudentId,
  }) async {
    final studentIds = <String>[];
    if (role == 'STUDENT') {
      final id = profile?.studentId;
      if (id != null && id.isNotEmpty) studentIds.add(id);
    } else if (role == 'PARENT') {
      if (selectedStudentId != null && selectedStudentId.isNotEmpty) {
        studentIds.add(selectedStudentId);
      } else {
        studentIds.addAll(profile?.parentStudentIds ?? const []);
      }
    }
    if (studentIds.isEmpty) return const [];

    final enrollmentBatches = await Future.wait(
      studentIds.map((studentId) async {
        return _getAllMaps('/api/v1/enrollments/student/$studentId');
      }),
    );
    final circleIds = <String>{};
    for (final batch in enrollmentBatches) {
      for (final row in batch) {
        final status = '${row['status'] ?? ''}'.toUpperCase();
        final circleId = row['circleId']?.toString();
        if (circleId == null || circleId.isEmpty) continue;
        if (status.isEmpty || status == 'ACTIVE') {
          circleIds.add(circleId);
        }
      }
    }
    if (circleIds.isEmpty) return const [];
    final circles = await Future.wait(
      circleIds.map((id) async {
        try {
          final response = await _client.dio.get<Map<String, dynamic>>(
            '/api/v1/circles/$id',
          );
          return mapCatalogItem(parseMap(response.data));
        } on DioException {
          for (final batch in enrollmentBatches) {
            for (final row in batch) {
              if (row['circleId']?.toString() == id) {
                return mapCatalogItem({
                  'id': id,
                  'name': row['circleName'] ?? id,
                  'circleName': row['circleName'],
                  'status': row['status'],
                  'studentName': row['studentName'],
                });
              }
            }
          }
          return null;
        }
      }),
    );
    return circles.whereType<CatalogItem>().toList(growable: false);
  }

  @override
  Future<CatalogItem> getById({
    required AppDestination destination,
    required String id,
    WorkspaceProfile? profile,
    String? role,
  }) async {
    try {
      if (destination == AppDestination.messages) {
        return await _findInMine('/api/v1/messages/mine', id);
      }
      if (destination == AppDestination.notifications) {
        return await _findInMine('/api/v1/notifications/mine', id);
      }
      if (destination == AppDestination.admin) {
        return await _findInList(
          '/api/v1/admin/stuck-work',
          id,
          fallbackPath: '/api/v1/mosque-admins/join-requests',
        );
      }
      if (destination == AppDestination.circles &&
          role != null &&
          normalizeRole(role) == 'PARENT') {
        try {
          final response = await _client.dio.get<Map<String, dynamic>>(
            '/api/v1/circles/$id',
          );
          return mapCatalogItem(parseMap(response.data));
        } on DioException {
          final circles = await _listMemberCircles(
            profile: profile,
            role: 'PARENT',
            selectedStudentId: null,
          );
          for (final circle in circles) {
            if (circle.id == id) return circle;
          }
          rethrow;
        }
      }
      final path = _detailPath(destination, id, profile);
      final response = await _client.dio.get<Map<String, dynamic>>(path);
      final raw = response.data;
      if (raw == null) {
        throw const ServerFailure('Empty response');
      }
      return mapCatalogItem(parseMap(raw));
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<CatalogItem> _findInMine(String path, String id) async {
    for (final item in await _getAllItems(path)) {
      if (item.id == id) return item;
    }
    throw const ServerFailure('Item not found');
  }

  Future<CatalogItem> _findInList(
    String path,
    String id, {
    String? fallbackPath,
  }) async {
    try {
      for (final item in await _getAllItems(path)) {
        if (item.id == id || item.fields['resourceId'] == id) return item;
      }
    } on DioException catch (e) {
      if (fallbackPath == null || e.response?.statusCode != 403) {
        throw mapDioFailure(e);
      }
    }
    if (fallbackPath != null) {
      for (final item in await _getAllItems(fallbackPath)) {
        if (item.id == id) return item;
      }
    }
    throw const ServerFailure('Item not found');
  }

  String _detailPath(
    AppDestination destination,
    String id,
    WorkspaceProfile? profile,
  ) {
    switch (destination) {
      case AppDestination.admin:
        return '/api/v1/admin/stuck-work';
      case AppDestination.mosques:
        return '/api/v1/mosques/$id';
      case AppDestination.mosqueAdmins:
        return '/api/v1/mosque-admins/$id';
      case AppDestination.teachers:
        return '/api/v1/teachers/$id';
      case AppDestination.students:
        return '/api/v1/students/$id';
      case AppDestination.parentStudents:
        return '/api/v1/parent-students/$id';
      case AppDestination.circles:
        return '/api/v1/circles/$id';
      case AppDestination.enrollments:
        return '/api/v1/enrollments/$id';
      case AppDestination.attendance:
        return '/api/v1/attendance/$id';
      case AppDestination.achievements:
        return '/api/v1/achievements/$id';
      case AppDestination.messages:
        return '/api/v1/messages/mine';
      case AppDestination.notifications:
        return '/api/v1/notifications/mine';
      case AppDestination.payments:
        return '/api/v1/payments/$id';
      case AppDestination.reports:
        return '/api/v1/reports/$id';
      case AppDestination.progress:
        return '/api/v1/memorization/$id';
      case AppDestination.profile:
        return '/api/v1/users/me';
      case AppDestination.home:
        return '/api/v1/me/profile';
    }
  }

  Future<List<Map<String, dynamic>>> _getAllMaps(String path) async {
    const size = 100;
    final all = <Map<String, dynamic>>[];
    var page = 0;
    while (page < 50) {
      final response = await _client.dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {'page': page, 'size': size},
      );
      final items = parseMapList(response.data);
      all.addAll(items);
      if (pageIsLast(response.data, itemCount: items.length, size: size)) {
        break;
      }
      page++;
    }
    return all;
  }

  Future<List<CatalogItem>> _getAllItems(String path) async {
    return (await _getAllMaps(path)).map(mapCatalogItem).toList(growable: false);
  }

  List<CatalogItem> _dedupe(List<List<CatalogItem>> batches) {
    final seen = <String>{};
    final merged = <CatalogItem>[];
    for (final batch in batches) {
      for (final item in batch) {
        if (seen.add(item.id)) merged.add(item);
      }
    }
    return merged;
  }
}
