import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_json.dart';
import '../../../../core/network/mosque_scope.dart';
import '../../domain/entities/lookup_option.dart';

abstract interface class LookupRemoteDatasource {
  Future<List<LookupOption>> students({String? mosqueId});
  Future<List<LookupOption>> myChildren();
  Future<List<LookupOption>> teachers({String? mosqueId});
  Future<List<LookupOption>> circles({String? mosqueId});
  Future<List<LookupOption>> enrollments({
    String? circleId,
    String? studentId,
    String? mosqueId,
  });
  Future<List<LookupOption>> mosques();
  Future<List<LookupOption>> searchUsers(String query);
  Future<List<LookupOption>> parentStudents();
}

final class LookupRemoteDatasourceImpl implements LookupRemoteDatasource {
  LookupRemoteDatasourceImpl(this._client);

  final ApiClient _client;

  static const _pageSize = 100;

  @override
  Future<List<LookupOption>> students({String? mosqueId}) => _list(
        '/api/v1/students',
        (raw) => LookupOption(
          id: '${raw['id']}',
          label: _label(raw, const ['fullName', 'name', 'email']),
          subtitle: raw['status']?.toString(),
          extra: {
            if (raw['userId'] != null) 'userId': '${raw['userId']}',
            if (raw['mosqueId'] != null) 'mosqueId': '${raw['mosqueId']}',
            if (raw['status'] != null) 'status': '${raw['status']}',
          },
        ),
        mosqueId: mosqueId,
      );

  @override
  Future<List<LookupOption>> myChildren() => _list(
        '/api/v1/parent-students/my-children',
        (raw) => LookupOption(
          id: '${raw['id']}',
          label: _label(raw, const ['fullName', 'name']),
          subtitle: raw['mosqueName']?.toString(),
        ),
      );

  @override
  Future<List<LookupOption>> teachers({String? mosqueId}) => _list(
        '/api/v1/teachers',
        (raw) => LookupOption(
          id: '${raw['id']}',
          label: _label(raw, const ['userName', 'fullName', 'name']),
          subtitle: raw['specialization']?.toString(),
          extra: {
            if (raw['userId'] != null) 'userId': '${raw['userId']}',
            if (raw['mosqueId'] != null) 'mosqueId': '${raw['mosqueId']}',
          },
        ),
        mosqueId: mosqueId,
      );

  @override
  Future<List<LookupOption>> circles({String? mosqueId}) => _list(
        '/api/v1/circles',
        (raw) => LookupOption(
          id: '${raw['id']}',
          label: _label(raw, const ['name']),
          subtitle: raw['teacherName']?.toString() ?? raw['status']?.toString(),
          extra: {
            if (raw['teacherId'] != null) 'teacherId': '${raw['teacherId']}',
            if (raw['mosqueId'] != null) 'mosqueId': '${raw['mosqueId']}',
            if (raw['startTime'] != null) 'startTime': '${raw['startTime']}',
            if (raw['status'] != null) 'status': '${raw['status']}',
          },
        ),
        mosqueId: mosqueId,
      );

  @override
  Future<List<LookupOption>> enrollments({
    String? circleId,
    String? studentId,
    String? mosqueId,
  }) async {
    final path = (studentId != null && studentId.isNotEmpty)
        ? '/api/v1/enrollments/student/$studentId'
        : '/api/v1/enrollments';
    var items = await _maps(path);
    if (mosqueId != null && mosqueId.isNotEmpty) {
      final circleMosqueById = await _circleMosqueById(items);
      items = items
          .where(
            (raw) => recordMatchesSelectedMosque(
              raw: raw,
              selectedMosqueId: mosqueId,
              circleMosqueById: circleMosqueById,
            ),
          )
          .toList(growable: false);
    }
    return items
        .where((raw) {
          if (circleId == null || circleId.isEmpty) return true;
          return '${raw['circleId']}' == circleId;
        })
        .map(
          (raw) => LookupOption(
            id: '${raw['id']}',
            label:
                '${raw['studentName'] ?? raw['studentId']} · ${raw['circleName'] ?? raw['circleId']}',
            subtitle: raw['status']?.toString(),
            extra: {
              if (raw['studentId'] != null) 'studentId': '${raw['studentId']}',
              if (raw['circleId'] != null) 'circleId': '${raw['circleId']}',
              if (raw['status'] != null) 'status': '${raw['status']}',
            },
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<LookupOption>> mosques() => _list(
        '/api/v1/mosques',
        (raw) => LookupOption(
          id: '${raw['id']}',
          label: _label(raw, const ['name']),
          subtitle: raw['city']?.toString(),
        ),
      );

  @override
  Future<List<LookupOption>> searchUsers(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    try {
      final items = <Map<String, dynamic>>[];
      var page = 0;
      while (page < 50) {
        final response = await _client.dio.get<Map<String, dynamic>>(
          '/api/v1/users/search',
          queryParameters: {'page': page, 'size': _pageSize, 'q': trimmed},
        );
        final pageItems = parseMapList(response.data);
        items.addAll(pageItems);
        if (pageIsLast(
          response.data,
          itemCount: pageItems.length,
          size: _pageSize,
        )) {
          break;
        }
        page++;
      }
      return items
          .map(
            (raw) => LookupOption(
              id: '${raw['id']}',
              label: _label(raw, const ['fullName', 'email']),
              subtitle: raw['email']?.toString() ?? raw['role']?.toString(),
              extra: {
                if (raw['role'] != null) 'role': '${raw['role']}',
                if (raw['email'] != null) 'email': '${raw['email']}',
              },
            ),
          )
          .toList(growable: false);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  @override
  Future<List<LookupOption>> parentStudents() => _list(
        '/api/v1/parent-students',
        (raw) => LookupOption(
          id: '${raw['id']}',
          label:
              '${raw['parentName'] ?? raw['parentUserId']} → ${raw['studentName'] ?? raw['studentId']}',
          subtitle: raw['relationship']?.toString(),
          extra: {
            if (raw['studentId'] != null) 'studentId': '${raw['studentId']}',
          },
        ),
      );

  Future<List<LookupOption>> _list(
    String path,
    LookupOption Function(Map<String, dynamic> raw) map, {
    String? mosqueId,
  }) async {
    final items = await _maps(path);
    return items
        .where((raw) {
          if (mosqueId == null || mosqueId.isEmpty) return true;
          return recordMatchesSelectedMosque(
            raw: raw,
            selectedMosqueId: mosqueId,
          );
        })
        .map(map)
        .toList(growable: false);
  }

  Future<Map<String, String>> _circleMosqueById(
    List<Map<String, dynamic>> enrollments,
  ) async {
    final circles = await _maps('/api/v1/circles');
    final map = <String, String>{
      for (final circle in circles)
        if ('${circle['id'] ?? ''}'.isNotEmpty)
          '${circle['id']}': '${circle['mosqueId'] ?? ''}',
    };
    final missing = enrollments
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

  Future<List<Map<String, dynamic>>> _maps(String path) async {
    try {
      final all = <Map<String, dynamic>>[];
      var page = 0;
      while (page < 50) {
        final response = await _client.dio.get<Map<String, dynamic>>(
          path,
          queryParameters: {'page': page, 'size': _pageSize},
        );
        final items = parseMapList(response.data);
        all.addAll(items);
        if (pageIsLast(
          response.data,
          itemCount: items.length,
          size: _pageSize,
        )) {
          break;
        }
        page++;
      }
      return all;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  String _label(Map<String, dynamic> raw, List<String> keys) {
    for (final key in keys) {
      final value = raw[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return '${raw['id'] ?? ''}';
  }
}
