import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../visual/fake_api.dart';

/// What `POST /encouragements` answers.
enum Sending { ok, limit, fail }

/// A parent with [children] children; "today" is Thursday 2026-12-31.
final class FakeFamily implements HttpClientAdapter {
  /// [excused] are sessions already excused, with the excuse not yet confirmed.
  FakeFamily({this.children = 1, Iterable<String> excused = const []})
    : _excused = {...excused};

  final int children;
  var sending = Sending.ok;

  /// Paths containing one of these answer 500.
  final failing = <String>{};
  final requests = <({String method, String path, Object? body})>[];
  final Set<String> _excused;

  static const names = ['Maryam Al-Hashimi', 'Lukas Bergmann', 'آمنة الزهراء'];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path.replaceFirst('/api/v1/', '');
    requests.add((method: options.method, path: path, body: options.data));
    if (failing.any(path.contains)) return _json(500, null, 'Unavailable');
    if (options.method == 'POST' && path == 'encouragements') {
      return switch (sending) {
        Sending.ok => _json(200, {
          'id': 'n9',
          'studentId': (options.data as Map)['studentId'],
          'code': (options.data as Map)['code'],
          'parentName': 'Amina',
        }),
        Sending.limit => _json(
          400,
          null,
          'Daily encouragement limit reached for this student',
        ),
        Sending.fail => _json(500, null, 'Unavailable'),
      };
    }
    if (path.endsWith('/excuse')) {
      _excused.add(path.split('/')[1]);
      return _json(200, const <String, Object?>{});
    }
    final data = _data(path);
    if (data != null) return _json(200, data);
    return (FakeApi(role: 'PARENT'))
        .fetch(options, requestStream, cancelFuture);
  }

  ResponseBody _json(int status, Object? data, [String message = 'ok']) =>
      ResponseBody.fromString(
        jsonEncode({
          'success': status == 200,
          'message': message,
          'data': data,
        }),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  Object? _data(String path) {
    final parts = path.split('/');
    if (path == 'me/profile') {
      return {
        'profileId': 'p1',
        'mosqueId': 'm1',
        'mosqueName': 'مسجد النور · Al-Noor Mosque',
        'membershipStatus': 'ASSIGNED',
        'parentStudentIds': [for (var i = 1; i <= children; i++) 's$i'],
      };
    }
    if (path == 'parent-students/my-children') {
      return [
        for (var i = 0; i < children; i++)
          {'id': 's${i + 1}', 'fullName': names[i], 'memorizedJuz': 12 - i * 4},
      ];
    }
    if (parts.first == 'journey' && parts[1] == 'student') {
      final index = int.parse(parts[2].substring(1)) - 1;
      final journey = FakeApi(role: 'PARENT').journey;
      return {
        ...journey,
        'studentId': parts[2],
        'fullName': names[index],
        'memorizedJuz': 12 - index * 4,
        'week': {
          ...journey['week']! as Map<String, Object?>,
          // The second child has not attended yet this week.
          if (index == 1) 'sessionsAttended': 0,
        },
      };
    }
    if (parts.first == 'attendance' && parts[1] == 'student') {
      final first = parts[2] == 's1';
      return [
        _session('a1', '2026-12-29', first ? 'ABSENT' : 'PRESENT'),
        _session('a2', '2026-12-22', 'PRESENT'),
        _session('a3', '2026-12-15', 'LATE'),
      ];
    }
    if (parts.first == 'goals') {
      return [
        {
          'id': 'g1',
          'title': 'Surah Al-Mulk',
          'status': 'IN_PROGRESS',
          // Only the third child has a goal due soon.
          'dueDate': parts[2] == 's3' ? '2027-01-04' : '2027-02-20',
        },
        {
          'id': 'g2',
          'title': 'Revise Juz 30',
          'status': 'COMPLETED',
          'dueDate': '2026-12-20',
          'completedDate': '2026-12-18',
        },
      ];
    }
    if (parts.first == 'memorization') {
      return [
        _recitation('h1', 67, null, selfReported: true),
        _recitation('h2', 36, 'EXCELLENT', selfReported: false),
      ];
    }
    if (parts.first == 'achievements') {
      return [
        {'id': 'w1', 'type': 'MEMORIZATION', 'title': 'Juz Amma complete'},
      ];
    }
    if (parts.first == 'encouragements' && parts.length > 1) {
      return [
        {
          'id': 'n1',
          'studentId': parts[2],
          'code': 'PROUD',
          'parentName': 'Amina Al-Hashimi',
          'createdAt': '2026-12-30T18:00:00Z',
        },
      ];
    }
    return null;
  }

  Map<String, Object?> _session(String id, String date, String status) => {
    'id': id,
    'sessionDate': date,
    'status': _excused.contains(id) ? 'EXCUSED' : status,
    'circleName': 'Al-Fajr circle',
    'scheduledStart': '17:00:00',
    'absenceReason': _excused.contains(id) ? 'SICK' : null,
    'excuseSelfSubmitted': _excused.contains(id),
  };

  Map<String, Object?> _recitation(
    String id,
    int surah,
    String? grade, {
    required bool selfReported,
  }) => {
    'id': id,
    'surahNumber': surah,
    'ayahFrom': 1,
    'ayahTo': 12,
    'sessionDate': '2026-12-30',
    'grade': grade,
    'selfReported': selfReported,
    'verified': !selfReported,
    if (!selfReported) 'teacherNotes': 'Watch the madd.',
  };
}
